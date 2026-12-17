"""Synchronous SAT check. Use a fresh working directory."""
import json
from pathlib import Path
import shutil
import subprocess
import sys

import check
from measure import COMPILER

program = Path("examples/smooth.json")
root = Path(sys.argv[1])
p = json.loads(program.read_text())
root.mkdir(parents=True)
check.baseline(p,3,root)
hand = (root/"design.v").read_text().replace("module signalforge_top","module baseline")
(root/"hand.v").write_text(hand)
shutil.copyfile("miter.v",root/"miter.v")
subprocess.run([COMPILER,program,root/"generated","3","5","0","1"],check=True)
(root/"proof.ys").write_text("""read_verilog -sv generated/design.v hand.v miter.v
prep -top miter -flatten
memory_map
opt
sat -seq 12 -set-at 1 rst 1 -prove mismatch 0 -verify -show-inputs -show-outputs
""")
subprocess.run(["yosys","-s","proof.ys"],cwd=root,timeout=120,check=True)
