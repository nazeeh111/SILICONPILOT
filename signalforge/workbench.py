"""Make an offline report. Supports archived summaries without adjacent RTL."""
import json
import re
import sys
from pathlib import Path
from hashlib import sha256


def load(file):
    data = json.loads(file.read_text())
    for row in data["rows"]:
        name = row["label"]
        if not re.fullmatch("[a-z0-9-]+",name):
            raise ValueError("invalid candidate name")
        src = file.parent/name/"design.v"
        if src.is_file() and sha256(src.read_bytes()).hexdigest()==row.get("rtl_sha256"):
            row["verilog"] = src.read_text()
    exports = {r["rtl_sha256"]:r["verilog"] for r in data["rows"] if "verilog" in r}
    for row in data["rows"]:
        if row.get("rtl_sha256") in exports:
            row["verilog"] = exports[row["rtl_sha256"]]
    return data


if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit("usage: python3 workbench.py RUN/results.json ... > inspect.html")
    runs = [load(Path(arg)) for arg in sys.argv[1:]]
    template = Path(__file__).with_name("view.html").read_text()
    print(template.replace("/*RUNS*/[]",json.dumps(runs,allow_nan=False).replace("<","\\u003c")))
