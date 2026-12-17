# SignalForge

Compile a fixed FIR or real sliding correlation, optionally decimate the
result, and inspect the Verilog, error bound and ECP5 route. The compiler,
oracle and report run locally. No model, credentials or agent service are
needed. Apache-2.0 under the [repository license](../LICENSE).

[Stream and arithmetic contract](CONTRACT.md) · [Experiment](RESULTS.md) ·
[Search protocol](protocol.md) · [Physical test](BOARD.md)

## Try a stream

From the repository root, use opam 2 and OCaml 5.2.1. The local switch
takes time to build on first use. Install GMP development headers for
Zarith if your system requires them. The Python utilities use only the
standard library (3.12+). Put Icarus Verilog and vvp on PATH for simulation.
Use Yosys and nextpnr-ecp5 from OSS CAD Suite 2026-10-25 for implementation.
The [Linux workflow](../.github/workflows/signalforge.yml) pins the archive
and checksum and runs from a clean checkout.

```sh
cd signalforge
opam switch create . 5.2.1 --no-install
eval "$(opam env)"
opam install . --deps-only -y
dune build
mkdir -p work
dune exec signalforge -- examples/smooth.json work/fir 4 2 1 2
python3 check.py examples/smooth.json work/fir 4 2 1 2
python3 test.py
python3 bounded.py work/formal
```

Use `opam install .` for the installable library and CLI. The package is
distributed as source here. The Dune library exposes `Signalforge.program`,
`config`, `parse`, `failures`, `report` and `circuit`. Edit
[signalforge.ml](signalforge.ml) for the Hardcaml design. Edit
[examples/smooth.json](examples/smooth.json) for the stream and limits.

The positional arguments after the new output directory are coefficient
fraction bits, multiplier lanes, register stage (0/1) and FIFO slots.
The example emits `program.json`, `report.json` and `design.v`. An invalid
request exits 1. An infeasible error, rate or delay exits 2 with a report
and no RTL. For example, change the last four arguments to `0 1 0 1`
and use a fresh directory. Physical limits are pending until routing.
The compiler never replaces an existing output directory.

[check.py](check.py) is the independent software specification. Its
`trace(program, frac, lanes, staged, depth, directory)` function runs without
HDL tools or OCaml, generating `trace.txt` and returning error and traffic
statistics. The script also copies the testbench, runs Icarus and writes
`stream.vcd` for the first 180 cycles. Run in a disposable build directory.
Each trace row gives reset, input valid, signed input, output ready,
expected input ready, expected output valid and signed expected Q8 output.
Invalid output data is ignored. Use the exact same arguments as compile.
For the parallel comparison add `--baseline` with a new directory. It
overrides lanes, stage and depth to N, 0 and 1.

## Search and inspect

```sh
python3 measure.py examples/thin.json work/thin
python3 workbench.py work/thin/results.json > work/live.html
python3 verify_record.py
python3 replay.py work/replay
python3 workbench.py evidence/*/results.json > work/archive.html
```

Open either HTML file locally. Choose a case and trial, tighten the two
filters, inspect timing and error, and expand the source or record.
The generator embeds available adjacent Verilog after checking its SHA-256.
The archive includes selected exports. A fresh run retains every candidate,
compile report, simulation trace, waveform, synthesis script, Yosys log,
netlist, nextpnr log and timing JSON under its trial name. Use new directories.
The filters operate on recorded results and never rerun tools.

Trials named 0–3 are searches. The suffixes default, logic and hand are
seed-17 rebuilds using default synthesis, DSP-disabled synthesis or
[handwritten RTL](handwritten.v) with generated `params.vh`. The measured
ceiling is nextpnr TRELLIS_COMB, distinct from the classifier's mapped LUT4
equivalents. A missing route, timing miss, excess DSP/COMB or failed check
cannot win. A search with no winner exits unsuccessfully and leaves the
summary. Inspect individual failures even when another policy succeeds.
