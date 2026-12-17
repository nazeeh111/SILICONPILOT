"""Icarus replay of all archived finalists without OCaml or FPGA tools."""
import json
from pathlib import Path
import shutil
import sys

import check
from measure import digest

target = Path(sys.argv[1])
target.mkdir(parents=True)
for name in ("smooth","thin","match"):
    archive = Path("evidence")/name
    report = json.loads((archive/"results.json").read_text())
    for row in report["rows"]:
        if not row["label"].endswith("-default"):
            continue
        path = target/name/row["label"]
        path.mkdir(parents=True)
        rtl = archive/row["label"]/"design.v"
        if digest(rtl)!=row["rtl_sha256"]:
            raise ValueError(f"changed export {rtl}")
        shutil.copyfile(rtl,path/"design.v")
        stats = check.trace(report["program"],*row["config"],path)
        if not stats["numerical_ok"] or any(stats[k]!=row[k] for k in stats):
            raise ValueError(f"changed reference {rtl}")
        print(rtl,flush=True)
        check.simulate(path)
