"""Standalone Python oracle. Never consumes compiler coefficients or cycle counts."""
import argparse
import collections
import json
from pathlib import Path
import random
import shutil
import subprocess

HERE = Path(__file__).resolve().parent


def coefficients(p, frac):
    step = 2 ** (8 - frac)
    taps = p["taps"] if p["op"] == "correlate" else p["taps"][::-1]
    finite = []
    for x in taps:
        q, r = divmod(abs(x), step)
        finite.append((-1 if x < 0 else 1) * (q + (2*r >= step)) * step)
    return taps, finite  # oldest first


def trace(p, frac, lanes, staged, depth, directory):
    ideal, finite = coefficients(p, frac)
    n, d = len(ideal), p["decimate"]
    latency = len(range(0, n, lanes)) + staged + 1
    rng = random.Random(177)
    window = collections.deque(maxlen=n)
    queued = collections.deque()
    held = False
    data = 0
    count = stalls = transfers = accepted = max_wait = peak = 0
    rows = []
    # Real repository feature samples, clipped to the signed input range.
    csv = (HERE.parent / "data/banknote.csv").read_text().splitlines()
    samples = [-128,127,0,1,-1]*8 + [max(-128, min(127, round(
        16*float(row.split(",")[0])))) for row in csv[:128]]
    samples.extend(rng.randrange(-128,128) for _ in range(512))
    samples = iter(samples)
    exhausted = False
    for t in range(30000):
        reset = t in (0, n+1, 64, 65, 399, 801)
        ready = t > 65 and (t > 1400 or rng.randrange(4) != 0)
        if reset:
            window.clear()
            queued.clear()
            count = 0
            held = False
        if not held and not exhausted and (t < 66 or rng.randrange(5)):
            data = next(samples, None)
            exhausted = data is None
            held = not exhausted
        valid = bool(queued and queued[0][0] <= t)
        value = queued[0][1] if valid else 0
        if valid and ready:
            max_wait = max(max_wait, t - queued.popleft()[0])
            transfers += 1
        elif valid:
            stalls += 1
        can = not reset and len(queued) < depth and (
            not queued or queued[-1][0] <= t)
        rows.append(f"{int(reset)} {int(held)} {data or 0} {int(ready)} "
                    f"{int(can)} {int(valid)} {value}\n")
        if can and held:
            held = False
            accepted += 1
            window.append(data)
            count += 1
            if count >= n and (count-n) % d == 0:
                output = sum(a*b for a,b in zip(window,finite))
                exact = sum(a*b for a,b in zip(window,ideal))
                peak = max(peak, abs(output-exact))
                queued.append((t+latency, output))
        if exhausted and not queued:
            rows.extend(["0 0 0 1 1 0 0\n"] * (latency+3))
            break
    else:
        raise RuntimeError("oracle timeout")
    (directory/"trace.txt").write_text("".join(rows))
    bound = 128 * sum(abs(x-y) for x,y in zip(ideal,finite))
    return dict(bound_q8=bound, numerical_ok=bound <= p["max_error_q8"],
                cycles=len(rows), accepted=accepted, outputs=transfers,
                stalled=stalls, max_queue_cycles=max_wait, peak_error_q8=peak)


def baseline(p, frac, directory):
    taps = coefficients(p,frac)[1][::-1]
    params = [f"localparam N={len(taps)}, D={p['decimate']};",
              "function signed [9:0] tap(input integer k); begin case(k)"]
    params.extend(f"{i}: tap={x};" for i,x in enumerate(taps))
    params.append("default: tap=0; endcase end endfunction")
    (directory/"params.vh").write_text("\n".join(params)+"\n")
    shutil.copyfile(HERE/"handwritten.v",directory/"design.v")


def simulate(directory):
    shutil.copyfile(HERE/"tb.v",directory/"tb.v")
    subprocess.run(["iverilog","-g2012","-s","tb","-o","test.vvp","design.v",
                    "tb.v"],cwd=directory,check=True,timeout=30)
    subprocess.run(["vvp","test.vvp"],cwd=directory,check=True,timeout=30)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("program",type=Path)
    parser.add_argument("directory",type=Path)
    parser.add_argument("config",nargs=4,type=int,metavar="INT")
    parser.add_argument("--baseline",action="store_true")
    args = parser.parse_args()
    program = json.loads(args.program.read_text())
    if args.baseline:
        args.directory.mkdir(parents=True)
        args.config[1:] = [len(program["taps"]),0,1]
        baseline(program,args.config[0],args.directory)
    metrics = trace(program,*args.config,args.directory)
    print(metrics, flush=True)
    simulate(args.directory)
    if not metrics["numerical_ok"]:
        raise SystemExit("max_error_q8 exceeded despite RTL agreement")
