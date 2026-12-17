"""Fresh synthesis per attempt. Run from signalforge/ after dune build."""
import argparse
import hashlib
import itertools
import json
import os
from pathlib import Path
import subprocess
import time

import check

COMPILER = Path("_build/default/main.exe").resolve()
TARGET = ["nextpnr-ecp5","--25k","--package","CABGA381","--speed","6",
          "--json","net.json","--lpf-allow-unconstrained","--timing-allow-fail",
          "--report","route.json"]


def digest(file):
    return hashlib.sha256(file.read_bytes()).hexdigest()


def physical(path, p, seed, recipe):
    option = "-nodsp" if recipe == "logic" else ""
    script = ("read_verilog -sv design.v\n"
              f"synth_ecp5 {option} -top signalforge_top -json net.json\n")
    (path/"synth.ys").write_text(script)
    commands = [["yosys","-s","synth.ys"],
                TARGET + ["--freq",str(p["clock_mhz"]),"--seed",str(seed)]]
    for name, cmd in zip(("synth","route"),commands):
        with (path/(name+".log")).open("w") as log:
            subprocess.run(cmd,cwd=path,stdout=log,stderr=subprocess.STDOUT,
                           check=True,timeout=180)
    route = json.loads((path/"route.json").read_text())
    clock, = route["fmax"].values()
    if abs(clock["constraint"]-p["clock_mhz"]) > 0.001:
        raise ValueError("unmatched clock")
    cells = route["utilization"]
    resources = {k:cells[cell]["used"] for k,cell in
                 zip(("comb","ff","dsp","bram"),
                     ("TRELLIS_COMB","TRELLIS_FF","MULT18X18D","DP16KD"))}
    missed = violations(resources,clock["achieved"],p)
    return dict(**resources,mhz=clock["achieved"],failed=missed,
                route_sha256=digest(path/"route.json"))


def violations(resources,mhz,p):
    missed = [k for k in ("comb","dsp") if resources[k]>p["max_"+k]]
    if mhz < p["clock_mhz"]:
        missed.append("clock")
    return missed


def attempt(root, src, p, label, cfg, seed=1, recipe="default"):
    start = time.monotonic()
    path = root/label
    f,l,s,b = cfg
    row = dict(label=label,config=cfg,seed=seed,recipe=recipe)
    try:
        if recipe == "hand":
            path.mkdir()
            check.baseline(p,f,path)
        else:
            subprocess.run([COMPILER,src,path,*map(str,cfg)],check=True,
                           stdout=subprocess.DEVNULL,timeout=30)
        a,z = check.coefficients(p,f)
        delay = (len(a)+l-1)//l+s+1
        rate = p["clock_mhz"]/(p["decimate"]+delay-1)
        row.update(bound_q8=128*sum(abs(x-y) for x,y in zip(a,z)),
                   latency=delay,input_msps=rate*p["decimate"],output_msps=rate,
                   rtl_sha256=digest(path/"design.v"))
        if recipe == "hand":
            row["params_sha256"] = digest(path/"params.vh")
        else:
            report = json.loads((path/"report.json").read_text())
            if any(report[k] != row[k] for k in ("latency","bound_q8")):
                raise ValueError("oracle disagrees with compiler")
        row.update(check.trace(p,*cfg,path))
        check.simulate(path)
        row.update(physical(path,p,seed,recipe))
        if not row["numerical_ok"]:
            row["failed"].append("max_error_q8")
        if delay > p["max_latency"]:
            row["failed"].append("max_latency")
        if rate*p["decimate"] < p["min_msps"]:
            row["failed"].append("min_msps")
    except (OSError,subprocess.SubprocessError,ValueError,RuntimeError,KeyError) as exc:
        row["failed"] = [type(exc).__name__]
    row["seconds"] = round(time.monotonic()-start,3)
    (root/(label+".json")).write_text(json.dumps(row,indent=2)+"\n")
    print(label,cfg,row["failed"],row.get("comb"),flush=True)
    return row


def grid(p):
    n = len(p["taps"])
    for f in range(9):
        a,z = check.coefficients(p,f)
        if 128*sum(abs(x-y) for x,y in zip(a,z)) > p["max_error_q8"]:
            continue
        for l,s,b in itertools.product(range(1,n+1),range(2),(1,2)):
            delay = (n+l-1)//l+1+s
            if delay <= p["max_latency"] and (p["clock_mhz"]*p["decimate"]
                    >= p["min_msps"]*(p["decimate"]+delay-1)):
                yield f,l,s,b


def rank(row):
    return (bool(row["failed"]),row.get("comb",float("inf")),-row.get("mhz",0))


def choose(options, rows, joint):
    seen = {r["config"] for r in rows}
    pool = [c for c in options if c not in seen]
    if not rows:
        return pool[0]
    best = min(rows,key=rank)
    f,l,s,b = best["config"]
    if not joint:
        target = [(f,max(c[1] for c in options),0,1),(f,l,1,1),(f,l,s,2)][len(rows)-1]
        return target if target in pool else min(pool,key=lambda c: (
            c[0],abs(c[1]-l),c[2]!=s,c[3]!=b))
    # Nearest observed route plus a novelty bonus. Penalize timing misses
    # and predict a lower mux cost when each lane has only one tap.
    n = max(c[1] for c in options)

    def score(c):
        def distance(row):
            x,y,u,v = row["config"]
            return abs(x-c[0])/4 + abs(y-c[1])/n + (u!=c[2]) + (v!=c[3])
        near = min(rows,key=distance)
        x,y,u,v = near["config"]
        def prior(f,l,s,b):
            return (f+2)*l + 40*(l<n) + 15*s + 15*b
        return (near.get("comb",5000)+300*bool(near["failed"])
                +prior(*c)-prior(x,y,u,v)-35*distance(near))
    return min(pool,key=score)


def run(src, root):
    root.mkdir(parents=True)
    os.environ["HOME"] = str(root.resolve())
    p = json.loads(src.read_text())
    started = time.monotonic()
    versions = {}
    for cmd in (["yosys","-V"],["nextpnr-ecp5","--version"],["iverilog","-V"]):
        out = subprocess.check_output(cmd,stderr=subprocess.STDOUT,text=True)
        versions[cmd[0]] = out.strip().splitlines()[0]
    result = dict(program=p,source_sha256=digest(src),versions=versions,rows=[],
                  search_seconds={},finalists={})
    for policy in ("sequential","joint"):
        tick = time.monotonic()
        options = list(grid(p))
        rows = []
        for i in range(min(4,len(options))):
            cfg = choose(options,rows,policy=="joint")
            rows.append(attempt(root,src,p,f"{policy}-{i}",cfg))
        result["search_seconds"][policy] = round(time.monotonic()-tick,3)
        result["rows"].extend(rows)
        if rows and not min(rows,key=rank)["failed"]:
            winner = min(rows,key=rank)
            result["finalists"][policy] = winner["label"]
            for recipe in ("default","hand","logic"):
                cfg = winner["config"]
                if recipe=="hand":
                    cfg = (cfg[0],len(p["taps"]),0,1)
                result["rows"].append(attempt(root,src,p,policy+"-"+recipe,
                                              cfg,17,recipe))
    result["total_seconds"] = round(time.monotonic()-started,3)
    (root/"results.json").write_text(json.dumps(result,indent=2)+"\n")
    if not result["finalists"]:
        raise SystemExit("no feasible finalist")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("source",type=Path)
    parser.add_argument("destination",type=Path)
    args = parser.parse_args()
    run(args.source,args.destination)
