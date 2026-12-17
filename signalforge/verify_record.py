"""Offline audit of frozen input hashes, trial choices, scores and trace statistics."""
import json
from pathlib import Path
import tempfile

import check
from measure import choose, digest, grid, rank, violations


def audit(case):
    record = json.loads((case/"results.json").read_text())
    src = Path("examples")/(case.name+".json")
    assert digest(src)==record["source_sha256"]
    p = record["program"]
    assert p==json.loads(src.read_text())
    rows = record["rows"]
    assert len(rows)==14
    with tempfile.TemporaryDirectory() as temp:
        path = Path(temp)
        for r in rows:
            r["config"] = tuple(r["config"])
            expected = check.trace(p,*r["config"],path)
            assert all(r[k]==v for k,v in expected.items()), r["label"]
            assert r["peak_error_q8"] <= r["bound_q8"] <= p["max_error_q8"]
            assert not violations(r,r["mhz"],p) and not r["failed"]
            assert r["config"] in grid(p)
            assert r["seconds"]>0
            design = case/r["label"]/"design.v"
            if design.exists():
                assert digest(design)==r["rtl_sha256"]
            if r["recipe"]=="hand":
                check.baseline(p,r["config"][0],path)
                assert digest(path/"params.vh")==r["params_sha256"]
                assert digest(path/"design.v")==r["rtl_sha256"]
    by_name = {r["label"]: r for r in rows}
    for policy in ("sequential","joint"):
        trials = []
        for i in range(4):
            row = by_name[f"{policy}-{i}"]
            assert row["config"]==choose(list(grid(p)),trials,policy=="joint")
            assert row["seed"]==1
            trials.append(row)
        best = min(trials,key=rank)
        assert record["finalists"][policy]==best["label"]
        for recipe in ("default","logic","hand"):
            rerun = by_name[f"{policy}-{recipe}"]
            assert rerun["seed"]==17 and rerun["recipe"]==recipe
            assert rerun["config"][0]==best["config"][0]
            if recipe!="hand":
                assert rerun["rtl_sha256"]==best["rtl_sha256"]
                assert rerun["config"]==best["config"]
    print(case,"14 records consistent")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("assertions required")
    for name in ("smooth","thin","match"):
        audit(Path("evidence")/name)
