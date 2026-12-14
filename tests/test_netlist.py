"""Actual synthesis/netlist differential checks and evidence-integrity failures."""
import hashlib
import json
from pathlib import Path
import shutil
import pytest
from siliconpilot.model import HardwareConfig
from siliconpilot.verification import verify_model
from siliconpilot.toolchain import run_build
from siliconpilot.netlist import run_netlist_verification, prepare_logic_only_build

TOOLS = all(shutil.which(name) for name in ('yosys', 'iverilog', 'vvp'))


def test_requires_existing_build_and_verification(tmp_path):
    with pytest.raises(ValueError, match='Missing design.v'):
        run_netlist_verification(tmp_path)


def tiny_model():
    return {'name': 'mapped-carry-check', 'input_size': 1,
            'layers': [{'op': 'dense', 'weights': [[1.25]], 'bias': [-0.125]}]}


@pytest.mark.skipif(not TOOLS, reason='Yosys and Icarus required')
def test_exact_mapped_netlist_and_detects_corrupt_expected(tmp_path):
    cfg = HardwareConfig(bits=4, fractional_bits=2, accumulator_bits=8)
    verify_model(tiny_model(), cfg, tmp_path, random_count=12)
    build = prepare_logic_only_build(tmp_path, tmp_path/'logic')
    tmp_path = tmp_path/'logic'
    assert build['dsp'] == 0  # This case must exercise actual upstream modeled cells.
    result = run_netlist_verification(tmp_path)
    assert result['passed'] and result['mapped_simulation_passed']
    assert result['scope'] == 'exact mapped ECP5 netlist'
    assert result['backpressure_cycles'] > 0
    expected = tmp_path / 'expected.hex'
    rows = expected.read_text().splitlines()
    rows[0] = '0' if rows[0] != '0' else 'f'
    expected.write_text('\n'.join(rows) + '\n')
    with pytest.raises(ValueError, match='expected.hex differs'):
        run_netlist_verification(tmp_path)
    assert not json.loads((tmp_path / 'netlist-verification.json').read_text())['passed']
    # Keep the simulator's independent wrong-answer control too. A consistent
    # digest alone cannot establish correctness.
    receipt = tmp_path / 'verification.json'
    altered = json.loads(receipt.read_text())
    altered['stimulus_sha256']['expected.hex'] = hashlib.sha256(expected.read_bytes()).hexdigest()
    receipt.write_text(json.dumps(altered))
    with pytest.raises(RuntimeError, match='Netlist command failed'):
        run_netlist_verification(tmp_path)
    assert not json.loads((tmp_path / 'netlist-verification.json').read_text())['passed']


@pytest.mark.skipif(not TOOLS, reason='Yosys and Icarus required')
def test_rejects_changed_synthesis_artifact(tmp_path):
    cfg = HardwareConfig(bits=4, fractional_bits=2, accumulator_bits=8)
    verify_model(tiny_model(), cfg, tmp_path, random_count=0)
    run_build(tiny_model(), cfg, tmp_path, route=False)
    with (tmp_path / 'synthesized.v').open('a') as out:
        out.write('\n// tampered artifact\n')
    with pytest.raises(ValueError, match='synthesized.v hash differs'):
        run_netlist_verification(tmp_path)


@pytest.mark.skipif(not TOOLS, reason='Yosys and Icarus required')
def test_dsp_blackboxes_use_explicit_generic_synthesis_fallback(tmp_path):
    model = {'name': 'dsp-fallback', 'input_size': 2,
             'layers': [{'op': 'dense', 'weights': [[0.75, 1.25], [-1.25, 0.75]], 'bias': [0.125, -0.125]}]}
    cfg = HardwareConfig(bits=8, fractional_bits=4, accumulator_bits=16)
    verify_model(model, cfg, tmp_path, random_count=12)
    build = run_build(model, cfg, tmp_path, route=False)
    assert build['dsp'] > 0
    report = run_netlist_verification(tmp_path)
    assert report['passed']
    assert report['mapped_simulation_passed'] is None
    assert not report['mapped_simulation_available']
    assert 'MULT18X18D' in report['unsupported_mapped_primitives']
    assert report['generic_netlist_sha256']
    assert report['backpressure_cycles'] > 0


@pytest.mark.skipif(not TOOLS, reason='Yosys and Icarus required')
def test_rerun_keeps_a_consistent_set_and_checks_every_supplied_word(tmp_path, monkeypatch):
    from siliconpilot import verification

    cfg = HardwareConfig(bits=4, fractional_bits=2, accumulator_bits=8)
    rows = [[1], [2], [-1], [-2]]
    original = verify_model(tiny_model(), cfg, tmp_path, rows)
    run_build(tiny_model(), cfg, tmp_path, route=False)

    def snapshot():
        return {f.name: hashlib.sha256(f.read_bytes()).digest() for f in tmp_path.iterdir() if f.is_file()}

    before = snapshot()
    with monkeypatch.context() as context:
        context.setattr(verification, "_simulate", lambda *a:
                        "PASS samples=72 cycles=999 stalls=1 first_latency=2 reset_checks=3")
        with pytest.raises(RuntimeError, match="76 samples"):
            verify_model(tiny_model(), cfg, tmp_path, rows[::-1])
    assert snapshot() == before
    assert run_netlist_verification(tmp_path)["passed"]

    verified = verify_model(tiny_model(), cfg, tmp_path, rows[::-1])
    assert verified["supplied_vectors"] != original["supplied_vectors"]
    assert not json.loads((tmp_path / "netlist-verification.json").read_text())["passed"]

    receipt = tmp_path / "verification.json"
    legacy = {**verified, "schema_version": 1}
    del legacy["stimulus_sha256"]
    for record in (verified, legacy):
        receipt.write_text(json.dumps(record))
        for filename in ("inputs.hex", "expected.hex"):
            path = tmp_path / filename
            data = path.read_bytes()
            path.write_bytes(data[:-2] + (b"a\n" if data[-2:] != b"a\n" else b"b\n"))
            with pytest.raises(ValueError, match=f"{filename} suffix"):
                run_netlist_verification(tmp_path)
            path.write_bytes(data)
    del legacy["supplied_vectors"]
    receipt.write_text(json.dumps(legacy))
    assert "counts only" in run_netlist_verification(tmp_path)["rtl_stimulus_binding"]

    receipt.write_text(json.dumps(verified))
    with (tmp_path / "tb_streaming.v").open("a") as tb:
        tb.write("// changed testbench\n")
    with pytest.raises(ValueError, match="tb_streaming.v differs"):
        run_netlist_verification(tmp_path)
    assert not json.loads((tmp_path / "netlist-verification.json").read_text())["passed"]
