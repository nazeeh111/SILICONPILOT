# Frozen before evaluation

Development family only: undecimated FIR (smooth). Hold out *all* decimating
FIR and *all* correlation programs, including their coefficients, from
policy development. Cases thin and match represent these families. No
training data. Fix both policies and budgets before routing these cases.

Compare sequential tuning (minimum admissible precision, then choose lanes,
then schedule, then buffer) with joint exploration over the same legal
grid. Four full implementation attempts per policy per case, no shared
cache. Rank routes satisfying all limits by lowest TRELLIS_COMB then
highest internal Fmax. Report failures and elapsed costs, not just winners.
A route is one unit of search cost, not a promise of equal wall time.
Recompile winners from source with another seed. Compare an independently
written same-ABI circuit at matched precision and run an alternative
synthesis recipe. Device-only ECP5-25K CABGA381 speed 6, no pin plan.
