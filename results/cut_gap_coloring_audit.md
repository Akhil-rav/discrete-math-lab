# Adversarial checks of the coloring lower bound

## Reading the argument at d3e4421

I found no gap in the stated range. This is a second derivation by Codex,
not external refereeing. The [current proof](../notes/cut_gap_bounds.md)
removes two numerical restrictions. Here is what needed checking in the
earlier version.

* An external triple leaves exactly one choice of internal edge per
  unused bundle. If Hall fails on two bundles, the deficit charge is at
  least $2k-5$, including repeats against external colors. At $(5,1)$
  one bundle must be ordinary, so the actual charge is at least six,
  exceeding the budget five. A single obstructing bundle consumes at
  least $k-2$. Two different such bundles would each cost this amount
  because the external edges were exposed first.
* The ordinary triples need distinct complementary core **copies**.
  There are exactly enough. Counting repeats within nonrainbow triples
  and across rainbow triples does not double count. The inequality
  $k-r-1>r+1$ becomes equality at $k=2r+2$, so this step alone cannot
  extend the range. The revised proof counts every factor instead.
* In the averaging argument put $n=k-1$. A pair in separate blocks
  can have the same unavailable factor, including when the ports
  share an external edge. The worst sum is then $(k-1)/n^2=1/n$.
  In one block disjoint edges have different unavailable factors and
  sum to $(k-2)/(n(n-1))=1/n$. Within-factor external collisions and
  repetitions across factors use separate units of deficit.
* With $D=k+r-1$, $e$ external repeats and $f$ nonrainbow factors,
  the old contradiction requires $n(k-f)>\binom{D-f+1}{2}$.
  The difference increases by $r-f$ at each step while $f<r$.
  At $(k,r)=(13,5)$ the zero-step difference is $156-153=3$,
  but at $(15,6)$ it is $210-210=0$. This is a real limitation of
  the estimate, not a counterexample to the graph result.

## Direct search

Run from the repository root:

```text
python -B experiments/cut_gap_partitions.py 4,1,4 5,1,5 5,2,6
python -B experiments/cut_gap_blocks.py
```

The first script constructs a multiplicity matrix, assigning separate
bits to all copies. A state is a partial partition, starting with
singleton colors. A depth-first search finds a rainbow matching or
certifies that none exists. Any avoiding coarsening must identify
two colors of this matching. Branch on every such pair. Each merge
costs one. At the last step a pair works exactly when both colors
occur in every rainbow matching, tested by forbidding each color.
A successful state at any depth is accepted.

Memoization sorts the endpoint multisets of nonsingleton classes,
minimizing over permutations of gadgets with identical roles.
Equal keys give a color-preserving correspondence up to color names:
match copies of each endpoint pair within the corresponding classes,
then match leftover singleton copies. No interchange of different
gadget types is used.

Python 3.13.7 returned the following results. None means no avoiding
partition at or below the stated deficit. The state counts refer to the
symmetry-reduced search and are not counts of labeled colorings.

| Degree | Specials | Deficit limit | States | Result |
|---:|---:|---:|---:|---|
|4|1|4|1,599|None|
|5|1|5|25,845|None|
|5|2|6|379,282|None|

A slower run without gadget or copy symmetry also excluded the first
two cases. It was stopped during the third. Only the completed reduced
search is used for the third case.

The second script tests the Hall deletion thresholds by augmenting paths.
It checks every deleted set up to the indicated budget. The last column
counts sets preventing saturation. Each of them contained exactly one
whole deleted star on the required side (either side for a square).

| Rows | Columns | Budget | Sets | Blocking |
|---:|---:|---:|---:|---:|
|3|3|3|130|6|
|3|4|4|794|3|
|4|4|5|6,885|104|
|4|5|6|60,460|64|
|5|5|7|726,206|2,110|
|5|6|8|8,656,937|1,505|

One more deletion in a square allows a two-row by $(n-1)$-column
rectangle, which blocks saturation without an isolated vertex for
$n\ge3$. This is why the proof handles zero external deficit separately.
The tests do not enumerate colorings of the simple expansions.
