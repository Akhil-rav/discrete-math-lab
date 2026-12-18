# Proof review at a2385e6

Two fresh Codex reviewers checked the original arguments separately.
This records an internal review, not external refereeing or Lean verification.

## Dense core

No gap found in [the construction](../notes/dense_gap.md). The exact
coloring lower bound uses both degree restrictions. In the core square
a missing partial matching removes at most the shorter dimension from
a Hall rectangle. The remaining deletion budget cannot isolate two
different vertices on adjacent choices. In the cut argument an outside
gadget's witness sees only the singleton core hit when no pair splits.
The two uses of expansion rely on separate thresholds: both the required
cut cost and the exact deficit are at most $2k-3$.

Running `python -B experiments/dense_gap.py` under Python 3.13.7 matched
all 12 rows in [the output](dense_gap.txt). The degree-five direct scan
includes 524,287 nonempty shores up to complement. The checker does not
search all colorings or construct every expanded graph.

## General estimates

No gap found in [the upper estimates](../notes/cut_gap_upper_bounds.md).
The one-sided differences of consecutive Hall shores matter: a crossing
edge can reverse orientation even when its boundary membership stays
fixed. Both directional exit counts of each difference are below the
degree, forcing balance. This explains the matching-specific bound.

In the deficit-one-above-degree proof, each selected separating matching
distinguishes exactly one axis of the keeper cube. The six face cuts
force cut-space dimension at least four on the eight correction edges.
The contraction cannot have a two-edge star since that would contradict
the distinguishing bits. The resulting degree sum would be at least
twenty on just eight edges. The common-boundary argument works because
each selected Hall shore lies in one original component.

The ratio estimate tending to 4/3 assumes high edge connectivity. The
[branching construction](../notes/branching_gap.md) has ordinary two-edge
boundaries even after expansion, so it does not contradict that estimate.
The unrestricted degree-dependent bound still tends to two.
