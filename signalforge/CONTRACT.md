# SignalForge stream ABI v1

One rising clk. Assert synchronous active-high rst on the first edge.
On reset both in_ready and out_valid are masked low and the edge discards all
history, phase, partial sums and queued words. Otherwise a transfer requires
valid AND ready at that edge. Hold valid and data until accepted or reset.
Bubbles do nothing to sample history. No side channels or clock crossings.

Module signalforge_top takes clk, rst, in_valid, in_data[7:0] (signed integer)
and out_ready. It drives in_ready, out_valid and out_data[23:0] (signed Q8,
divide by 256). Each program is FIR or sliding real correlation with a fixed
template, followed by keep-one-in-D. 1..16 integer taps in [-256,256] specify
ideal coefficients divided by 256. FIR order newest first, correlation
template oldest first. D in 1..16. Emit at accepted samples N, N+D, ...,
N = tap count. No padding. Only emit full windows.

Round coefficients once to nearest multiple of 2^(8-frac) in tap units,
ties away from zero, frac 0..8. Products and sums exact, no saturation or
wrap. Every partial sum in output units has magnitude <= 16*128*256.
Absolute real error <= 128 * sum(abs(tap - rounded)) / 256 for every
window by triangle inequality. max_error_q8 uses integer output units.

Issue only when idle with a free FIFO slot after same-edge dequeue, even
for skipped windows. Depth 1 or 2, ordered, no fall-through. On an emitting
acceptance at edge t reserve one slot. Compute ceil(N/lanes) groups, followed
by one extra register cycle if staged. First possible output transfer is
edge t + latency where latency = groups + staged + 1. Next acceptance
possible on that same edge. With an always-ready sink and saturated source,
D + latency - 1 clocks per output, D inputs per period after warm-up.
FIFO residence beyond first possible transfer is queueing delay and can be
unbounded. Limits specify max compute latency in clocks and minimum sustained
input MS/s at clock_mhz, plus ECP5 logic cell and multiplier ceilings.
