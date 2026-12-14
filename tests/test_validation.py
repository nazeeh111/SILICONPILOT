"""Keep software decisions independently checkable from testbench words."""
import hashlib
import itertools
import json
from pathlib import Path
import shutil
import sys

import pytest

from siliconpilot import cli, verification
from siliconpilot.dataset import load_dataset
from siliconpilot.model import HardwareConfig, load_model, validate_model
from siliconpilot.validation import diagnose, load_validation

ROOT = Path(__file__).resolve().parents[1]
MODEL = ROOT / "models/banknote_4x8x2.json"
TINY = validate_model({"input_size": 1, "layers": [
    {"op": "dense", "weights": [[-1], [1]], "bias": [0, 0]},
]})


def test_all_published_validation_counts_and_sensitivity_without_test_scoring():
    published = json.loads((ROOT / "models/validation_accuracy.json").read_text())
    assert len(published) == 12
    for entry in published:
        model = load_model(ROOT / "models" / (entry["model"] + ".json"))
        cfg = HardwareConfig.from_dict(entry["config"])
        data = load_validation(model, ROOT)
        result = diagnose(model, cfg, data)
        reference = entry["validation"]
        assert result["samples"] == reference["samples"] == 275
        assert result["integer_correct"] == reference["correct"]
        assert result["integer_top_ties"] == reference["tied_scores"]
        assert result["accuracy"] == reference["accuracy"]
        limit = result["input_limit"]
        assert result["integer_correct"] <= limit["maximum_correct"] <= 275
        assert result["sensitivity"]["samples"] == 269
        assert limit["maximum_correct"] == (271 if cfg.bits == 4 else 275)


def test_collision_witness_and_directly_replayable_first_flip():
    model = load_model(MODEL)
    data = load_validation(model, ROOT)
    cfg = HardwareConfig(bits=4, fractional_bits=1)
    result = diagnose(model, cfg, data)
    assert result["float_correct"] == 275 and result["changed_decisions"] == 18
    assert result["integer_correct"] == 257 and result["sensitivity"]["integer_correct"] == 254
    limit = result["input_limit"]
    assert limit["distinct_codes"] == 82 and limit["conflicting_codes"] == 2
    assert limit["minimum_errors"] == 4
    i, j = limit["first_conflict"]["validation_indices"]
    a, b = (diagnose(model, cfg, data, k)["row"] for k in (i, j))
    assert a["input_hex"] == b["input_hex"] == "0000"
    assert a["standardized_inputs"] != b["standardized_inputs"] and a["label"] != b["label"]
    assert a["integer_scores"] == b["integer_scores"]
    row = result["row"]
    assert (row["validation_index"], row["source_row"], row["vector_index"]) == (16, 107, 94)
    assert row["input_hex"] == "0f1f" and row["expected_hex"] == "1e"
    assert row["integer_inputs"] == [-1, 1, -1, 0] and row["integer_scores"] == [-2, 1]
    with pytest.raises(ValueError, match="zero-based"):
        diagnose(model, cfg, data, 275)


def test_bound_matches_exhaustive_deterministic_lookup(tmp_path):
    path = tmp_path / "validation.json"
    inputs = [[-.1], [0], [.1], [.7], [.8], [1]]
    labels = [0, 1, 1, 1, 0, 1]
    path.write_text(json.dumps({"inputs": inputs, "labels": labels}))
    result = diagnose(TINY, HardwareConfig(bits=3, fractional_bits=0), load_validation(TINY, ROOT, path))
    # Exactly two input codes. Enumerate every possible class assignment.
    best = max(sum(answer[round(x)] == label for (x,), label in zip(inputs, labels, strict=True))
               for answer in itertools.product(range(2), repeat=2))
    assert result["input_limit"]["maximum_correct"] == best == 4
    assert result["integer_top_ties"] == 3
    assert "sensitivity" not in result


@pytest.mark.parametrize("change", [
    {"inputs": [[]]}, {"inputs": [[True]]}, {"inputs": [[float("nan")]]},
    {"inputs": [["1"]]}, {"labels": [2]}, {"labels": [False]}, {"labels": [.1]},
    {"labels": [-1]}, {"labels": []}, {"labels": [0, 1]}, {"split": "test"},
])
def test_bad_import_refused_before_verification_output(tmp_path, monkeypatch, capsys, change):
    model, path = tmp_path / "model.json", tmp_path / "rows.json"
    model.write_text(json.dumps(TINY))
    path.write_text(json.dumps({"inputs": [[0]], "labels": [0], **change}))
    out = tmp_path / "design"
    monkeypatch.setattr(sys, "argv", ["siliconpilot", "verify", str(model), "--out", str(out),
                                     "--validation-data", str(path)])
    with pytest.raises(SystemExit) as exc:
        cli.main()
    assert exc.value.code == 2
    assert "validation" in capsys.readouterr().err.lower()
    assert not out.exists()


@pytest.mark.parametrize("change", ["overlap", "swap", "scale", "source"])
def test_drift_never_becomes_a_new_validation_measurement(tmp_path, change):
    (tmp_path / "models").mkdir()
    (tmp_path / "data").mkdir()
    src = tmp_path / "data/banknote.csv"
    shutil.copyfile(ROOT / "data/banknote.csv", src)
    m = json.loads((ROOT / "models/dataset_manifest.json").read_text())
    s = m["split_indices"]
    if change == "overlap":
        s["validation"][0] = s["train"][0]
    if change == "swap":
        s["validation"], s["test"] = s["test"], s["validation"]
    if change == "scale":
        m["preprocessing"]["mean"][0] += .01
    if change == "source":
        src.write_bytes(src.read_bytes() + b"\n")
        m["csv_sha256"] = hashlib.sha256(src.read_bytes()).hexdigest()
    (tmp_path / "models/dataset_manifest.json").write_text(json.dumps(m))
    with pytest.raises(ValueError, match="split identity|preprocessing|banknote.csv"):
        load_dataset(tmp_path, "validation")


def test_incomplete_simulator_pass_is_refused(tmp_path, monkeypatch):
    monkeypatch.setattr(verification.shutil, "which", lambda name: name)
    monkeypatch.setattr(verification, "_simulate", lambda *a:
                        "PASS samples=72 cycles=999 stalls=1 first_latency=2 reset_checks=3")
    with pytest.raises(RuntimeError, match="73 samples"):
        verification.verify_model(TINY, HardwareConfig(), tmp_path, vectors=[[1]])
    assert not (tmp_path / "verification.json").exists()


def accepted_transfers(path):
    """Read Icarus top-level VCD handshakes from values before each rising edge."""
    names, state, changes = {}, {}, {}
    transfers = {"in": [], "out": []}
    top = False

    def advance():
        if (changes.get("clk") == 1 and state.get("clk") == 0
                and state.get("active") == 1 and state.get("rst") == 0):
            for port, words in transfers.items():
                if state[port + "_valid"] and state[port + "_ready"]:
                    words.append(state[port + "_data"])
        state.update(changes)
        changes.clear()

    with path.open() as stream:
        for raw in stream:
            line = raw.strip()
            if line.startswith("$scope"):
                top = line.split()[2] == "tb"
            elif top and line.startswith("$var"):
                fields = line.split()
                names[fields[3]] = fields[4]
            elif line.startswith("#"):
                advance()
            elif line.startswith("b"):
                bits, token = line[1:].split()
                if token in names:
                    changes[names[token]] = None if set(bits) - set("01") else int(bits, 2)
            elif line[:1] in ("0", "1", "x", "z") and line[1:] in names:
                changes[names[line[1:]]] = int(line[0]) if line[0] in "01" else None
    advance()
    return transfers


@pytest.mark.skipif(not (shutil.which("iverilog") and shutil.which("vvp")), reason="Icarus required")
def test_validation_receipt_matches_actual_core_and_streaming_vectors(tmp_path):
    model = load_model(MODEL)
    data = load_validation(model, ROOT)
    cfg = HardwareConfig(bits=4, fractional_bits=1)
    forecast = diagnose(model, cfg, data)
    verified = verification.verify_model(model, cfg, tmp_path, vectors=data.vectors(cfg))
    assert verified["results"]["core"]["samples"] == verified["results"]["streaming"]["samples"] == 353
    assert forecast["supplied_vectors"] == verified["supplied_vectors"]
    assert forecast["model_sha256"] == json.loads((tmp_path / "manifest.json").read_text())["model_sha256"]
    for name, field in (("inputs", "input_hex"), ("expected", "expected_hex")):
        lines = (tmp_path / f"{name}.hex").read_bytes().splitlines(keepends=True)
        assert lines[94] == (forecast["row"][field] + "\n").encode()
        assert hashlib.sha256(b"".join(lines[78:])).hexdigest() == forecast["supplied_vectors"][name + "_sha256"]

    for interface in ("core", "streaming"):
        detail = verified["results"][interface]
        assert detail["trace_complete"] and detail["trace_cycles"] == detail["simulation_cycles"]
        transfers = accepted_transfers(tmp_path / detail["waveform"])
        for port, count, filename, example in (("in", 4, "inputs.hex", 0x0F1F), ("out", 2, "expected.hex", 0x1E)):
            words = [int(word, 16) for word in (tmp_path / filename).read_text().splitlines()]
            assert words[94] == example
            if interface == "streaming":
                words = [(word >> (4 * i)) & 15 for word in words for i in range(count)]
            assert transfers[port] == words


@pytest.mark.skipif(not (shutil.which("iverilog") and shutil.which("vvp")), reason="Icarus required")
def test_short_waveform_is_identified_separately_from_checked_count(tmp_path, monkeypatch):
    monkeypatch.setattr(verification, "TRACE_CYCLES", 15)
    verified = verification.verify_model(TINY, HardwareConfig(), tmp_path)
    for key in ("core", "streaming"):
        detail = verified["results"][key]
        assert detail["samples"] == 72
        assert not detail["trace_complete"] and detail["trace_cycles"] == 15
        assert len(accepted_transfers(tmp_path / detail["waveform"])["in"]) < 72


def test_validation_snapshot_survives_path_replacement_and_scores_each_precision_once(tmp_path, monkeypatch):
    from siliconpilot import compiler, dataset, search, toolchain
    path = tmp_path / "rows.json"
    original = b'{"inputs":[[-1.0],[0.75]],"labels":[0,1]}'
    path.write_bytes(original)
    ranked, checked = [], []
    real_compile = compiler.compile_model
    real_score = dataset.score_rows

    def compile_then_change(*args):
        path.write_text('{"inputs":[[1.0]],"labels":[0]}')
        return real_compile(*args)

    def score(*args):
        ranked.append(args[1])
        return real_score(*args)

    def verify(model, cfg, dest, vectors):
        checked.append(vectors)
        return {"passed": True}

    def build(*args, **kwargs):
        return {"lut": 1, "ff": 1, "synthesis_seconds": .1, "route_seconds": .1,
                "compile_seconds": .2, "routed": True, "fmax_mhz": 50., "dsp": 0, "bram": 0}

    monkeypatch.setattr(compiler, "compile_model", compile_then_change)
    monkeypatch.setattr(dataset, "score_rows", score)
    monkeypatch.setattr(verification, "verify_model", verify)
    monkeypatch.setattr(toolchain, "run_build", build)
    result = search.optimize(TINY, [HardwareConfig(), HardwareConfig(pipeline=True)], ROOT, tmp_path / "run",
                             max_evaluations=1, validation_data=path)
    assert len(ranked) == 1 and checked == [[[-32], [24]]]
    assert result["validation"]["file_sha256"] == hashlib.sha256(original).hexdigest()
    assert all(c["accuracy"] == 1 for c in result["candidate_pool"])


def test_model_cannot_silently_use_an_inconsistent_transform():
    model = load_model(MODEL)
    model["metadata"]["preprocessing"]["scale"][1] *= 2
    with pytest.raises(ValueError, match="preprocessing"):
        load_validation(model, ROOT)


def test_validation_file_alias_is_refused_before_any_generated_output(tmp_path, monkeypatch):
    rows = tmp_path / "inputs.hex"
    original = b'{"inputs":[[0,0,0,0]],"labels":[0]}'
    rows.write_bytes(original)
    monkeypatch.setattr(sys, "argv", ["siliconpilot", "build", str(MODEL), "--out", str(tmp_path),
                                     "--validation-data", str(rows)])
    with pytest.raises(SystemExit) as exc:
        cli.main()
    assert exc.value.code == 2 and rows.read_bytes() == original
    assert list(tmp_path.iterdir()) == [rows]
