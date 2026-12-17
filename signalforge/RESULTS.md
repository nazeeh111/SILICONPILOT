# What four routes bought

**Sequential tuning used fewer combinational cells on both reserved cases.**
The joint policy retained the common starting design twice. Sequential
added a subtotal register, paying one more compute clock. With DSP mapping
disabled the decimator comparison flips by one cell. This small experiment
does not establish a general ranking.

## Rebuilt finalists

[Recorded clean Linux run](https://github.com/nazeeh111/SILICONPILOT/actions/runs/49977948575)
at `84c1b21912e0342fbe3d89e5d0d078374e453820`. [Trial summaries](evidence/)
include commands' inputs, tool versions, timing, resources, failures, hashes
and costs. See [measure.py](measure.py) for exact command construction.
The [CI bundle](https://github.com/nazeeh111/SILICONPILOT/actions/runs/49977948575/artifacts/17082070692)
includes finalist logs and raw route reports while retained by GitHub.
Regenerate with the [local instructions](README.md).

The table uses fresh seed-17 rebuilds on LFE5U-25F CABGA381 speed 6,
50 MHz target, OSS CAD Suite 2026-10-25. Clock is the internal register
path estimate from nextpnr. Compute and maximum observed queue delay
are in clocks. Input/output are sustained MS/s at the target from the
no-stall schedule. Error columns give bound / trace peak in Q8 units.
All rows use zero BRAM. Hand uses the same rounded coefficients and stream
semantics with a fully parallel datapath and one FIFO slot.

| Case | Design | COMB | FF | DSP | Clock MHz | Compute + queue | In / out | Error |
|---|---|---:|---:|---:|---:|---|---|---|
| thin | Sequential | 161 | 132 | 1 | 89.50 | 9 + 3 | 13.64 / 4.55 | 1024 / 797 |
| thin | Joint | 259 | 115 | 1 | 75.64 | 8 + 4 | 15 / 5 | 1024 / 797 |
| thin | Hand | 303 | 114 | 5 | 71.66 | 2 + 3 | 37.5 / 12.5 | 1024 / 797 |
| match | Sequential | 195 | 121 | 1 | 102.85 | 8 + 3 | 6.25 / 6.25 | 2048 / 1404 |
| match | Joint | 220 | 105 | 1 | 77.59 | 7 + 4 | 7.14 / 7.14 | 2048 / 1404 |
| match | Hand | 229 | 103 | 4 | 75.53 | 2 + 4 | 25 / 25 | 2048 / 1404 |

Synthesis comparison uses Yosys synth_ecp5 with default options and
`-nodsp` on the same Verilog, routed by the same nextpnr. Sequential /
joint COMB became 427 / 426 on thin and 226 / 271 on match. No independent
vendor synthesis or HLS tool was evaluated. An unconstrained I/O route
is neither timing signoff nor measured board performance.

## Accounting and evidence limits

The [protocol](protocol.md) was committed before the compiler and search.
Only smooth was designated for development. One held-out decimating FIR
and one held-out correlation represent their families. Each policy sees
only its own results. The finite grid is screened by the analytic error,
rate and latency limits. Sequential fixes the least legal precision,
compares minimum and maximum lanes, then tries staging and extra storage.
Joint uses a nearest routed candidate's COMB and failure penalty, adjusted
for lane count, precision, scheduling, storage and distance to earlier
trials. The heuristic was fixed before seeing held-out routes.

All 16 held-out seed-1 search attempts completed and met limits. The
budget matches tool calls, not seconds. Sequential took 10.729 s and
joint 14.052 s. These include acquisition, generation, oracle, simulation,
synthesis, routing and trial I/O. Including 12 seed-17 rebuilds and controls
the held-out runs took 42.589 s. Smooth added 15.044 s, bringing the
recorded experiment to 57.633 s over 42 attempts. Excludes installation,
CI overhead, development and later replication. No cache reuse between
trials. Sequential always ran first. One time sample per trial gives no
variance estimate. The first CI build failed on an unqualified Hardcaml
module before search and was repaired. No failed routes were dropped.

* **Analytic domain.** [Contract](CONTRACT.md) bounds rounding error for
  every legal signed byte window. There is no input quantization claim
  for real signals outside this integer interface.
* **Empirical.** The Python oracle uses chronological windows and a queue
  of due times. It recomputes tap rounding from source. Icarus compares
  readiness and validity every clock and data whenever valid, including
  stalled cycles. Directed reset, extremal and seeded random inputs include
  128 first-column repository features scaled by 16 and clipped. These
  are traffic samples, not application accuracy data. An injected wrong
  output must fail. Peak error covers evaluated windows, including results
  later flushed by reset. No exhaustive RTL or post-route equivalence claim.
* **Review.** Two independent fresh-context AI reviews covered compiler,
  arithmetic and protocol, then evaluation. They flagged separation of
  numerical and physical failures, elapsed cost, synthesis sensitivity
  and the scope of the archive audit. The oracle now reports over-budget
  agreement as failure. Route checks enforce measured limits.
  `verify_record.py` replays decisions, source identity and trace statistics.
  It does not reconstruct routing from the summaries. External human
  review and [board validation](BOARD.md) remain open.
* **Bounded RTL check.** [Yosys SAT run](https://github.com/nazeeh111/SILICONPILOT/actions/runs/49979328855)
  found no counterexample over 12 synchronous steps for smooth, frac 3,
  five lanes, direct, depth one. [miter.v](miter.v) compares ready,
  valid and valid data against independent parallel Verilog with reset
  asserted on step one and arbitrary later data, valid, ready and reset.
  This covers neither arbitrary depth nor other schedules. The same clean
  build regenerated the six archived finalist Verilogs with matching
  digests. Local Icarus replay checked 23,875 cycles across those exports.
  Each adjacent VCD is a short prefix of that replay.
