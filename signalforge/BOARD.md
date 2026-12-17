# Physical validation remains open

No identified board or programmer was available. The routes use automatically
assigned pins and lack external I/O delays. Never program those configurations.

1. Record board revision, FPGA marking, package, speed grade, oscillator,
   bank voltages, schematic, programming transport, approved recovery image
   and authorization. Re-target and remeasure if any device parameter differs.
2. Add an on-chip trace player and comparator around signalforge_top. Use
   one board clock for both. Synchronize reset release. Load trace.txt into
   synchronous ROM with a one-cycle prefetch, keeping reset high during
   prefetch. Drive fields 1–4 before each active edge. Compare fields 5–7
   on the edge, ignoring data only when expected valid is low. Latch first
   mismatch with row index, observed ports and expected fields. Preserve
   comparator state through DUT reset. Expose counters and mismatch through
   a documented debug interface with appropriate clock crossing.
3. Constrain the actual clock and every external pin and I/O standard.
   Include input/output delays for external synchronous paths. Check setup,
   hold, unconstrained endpoints and reset crossings. Save reports, exact
   source, pin map, tool versions, seed and bitstream digest. Account for
   wrapper resources separately. Stop for unresolved constraints.
4. With approval, load the checked volatile image and verify identity.
   Run all traces, including reset during work and stalled output. Repeat
   after a power cycle. Require zero protocol or value mismatches. Exercise
   a deliberate expected-word corruption to check the failure latch.
5. For sustained rate use a continuous source and ready sink after warm-up.
   Count accepted samples, first valid, transfers and elapsed clocks over
   complete periods. Measure oscillator frequency separately. Compare with
   the contract and report queue delay under pauses separately. Record
   device temperature, supply, repeat count, mismatch logs and trace hashes.
   Restore the previous image. Publish board observations separately.
