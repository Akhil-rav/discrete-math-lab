# Stress tests for the sharp ratio proof

Reviewed [the ten-page source at a3cda97](https://github.com/Akhil-rav/discrete-math-lab/blob/a3cda970677f00e0a6ca6afed0141a3bcf89309e/papers/sharp_cut_cover_ratio.tex)
on 21 December 2026. This internal review supplements the
[earlier proof check](sharp_ratio_audit.md). No counterexample or blocking
gap was found. No external review or formal verification is implied.

## Hand audit

* **Theorem 1 and Lemma 2, pp. 1–3.** A class of size p used in j factors
  loses p−j colors within those factors and p−1 globally. Summing proves
  the degree lower bound even for colors shared between factors. Equality
  at 3s = k−1 goes to the elementary two-star bound. In the nontrivial
  range, 3s < k−1 implies 2s ≤ k−2. The deficiency-two contradiction uses
  two *different* factor colors. If one color accounted for all z factors
  with just two nonsingle edges, it would cost at least 2z−2 units of b,
  impossible for z ≥ b+2. Once two colors occupy opposite diagonals in
  the endpoint-class grid, a third color has to agree in a coordinate
  with all four positions. Agreeing with the first diagonal forces it
  onto the second, where it misses the opposite corner.
* **Lemma 3, p. 4.** Merging shores containing whole contracted pairs
  keeps their union fixed. An entering path leaves again because both
  terminals lie outside. Thus the saved crossing edges cannot destroy
  the path certificate. This uses more than mere cut coverage.
* **Lemma 4, pp. 5–6.** The walk through the contact need not be rainbow.
  Its last variable arc d ends in M. After d any fixed steps before the
  contact cannot leave U for a reachable vertex and then return to U,
  since they are retained. Within the group the suffix stays there.
  A rainbow path to the head of d exists independently by membership in R.
  If it misses the fixed entry f, concatenating the fixed suffix can
  repeat colors only on identical arcs. Erasing cycles leaves a rainbow
  path avoiding f, which could take the exit. If two entries force the
  same head, take a simple rainbow path there and replace the prefix to
  the later tail by its fixed path in P. This removes the earlier entry
  since its head lies in M. Erasure cannot reintroduce it. In particular
  the argument works even if d was chosen *after* the contact.
  The second cover is used only when U is nonempty. The slots for
  absorbed groups have heads outside M, and all charged slots are
  internal to W, so none is a variable entry counted separately.
* **Theorem 5 and Lemma 6, pp. 6–8.** With no core inside, a split pair
  in another module contributes exactly one hit to a witness using an
  internal copy there. Its hits on the remaining full pairs were even.
  Adding one cannot turn a miss into a double hit. With one core vertex
  and two splits the bound is 2k−4+k−4 = 3k−8 > 2k−3 for k ≥ 9.
  With one two-input split and an incident route through it, the second
  route has both ends outside and must cross again. This gives at least
  (k−2)+(k−1)+1 = 2k−2. With no splits the slack is at least k−3r ≥ 3.
* **Lemma 7 and conclusion, pp. 8–9.** At the budget endpoint T = 2k−3
  the (1,1) intersection would give a one-edge old boundary. Degree
  balance excludes it. If rounding adds the lone port's external edge,
  missing the rounded boundary forces that port to match internally,
  hence exactly one original hit. A projected hit implies two by
  balance. Rounding need only keep the cost below T, with equality of
  old and new costs possible for unsplit cuts. The lifted upper cover
  supplies disjointness independently. The exact deficit uses Theorem 1
  after the cover lower bound, with no appeal to the limiting examples
  in the proof of Theorem 1.

## Independent finite checks

Run `python -B experiments/check_ratio_stress.py` with assertions enabled.
[Source](../experiments/check_ratio_stress.py) · [Expected output](ratio_stress.txt).
Python 3.13.7, standard library. Neither check imports a project verifier.

### Single edges

The first ten rows give side size n, degree k, host count, candidate
branches including pruned branches, and avoiding branches. The range is
all n = 2, 3, 4 at each k = 3, 4, 5, plus (5,3). There are 227 hosts up to
independent part permutations, including parallel edges and disconnected
graphs. Every regular host factors into permutations. Normalize one
factor to the identity and enumerate multisets of the remaining factors.
Sorting the row multisets and marking all column permutations identifies
exactly the part-preserving orbit. Retain one factorization per host.

For each factor choose a pair that repeats. Every avoiding partition
coarsens one of these starting partitions of deficit k. In the full range
2s ≤ k−2, at most one more merge is allowed for the tested degrees.
If a matching is still rainbow, a successful last merge must merge two
classes it uses. Bit sets indexed by perfect matchings test this condition
on all matchings. This accounts for 91,305,150 branches, with duplicates
possible. Only seven branches avoid rainbow perfect matchings. All seven
have a size n−1 matching avoiding every nonsingle edge, checked by listing
partial matchings directly. The count is of branches, not distinct colorings.

### Simultaneous charges

The last row tests two copies of a directed network sharing x and y.
In each copy use x→a→y, x→b→c→y and a→b→d→a, with colors in that
order 0,0,1,2,2,3,1,4. For each of the three triangle positions, either
keep the two heads or swap them. For each of the eight networks identify
the five colors across copies by every partial bijection (1,546 choices).
Of 12,368 cases, 6,680 reach every internal node by rainbow paths but
do not reach y. Only those cases continue to the representative test.

For every representative choice, delete the representative of each
reachable exit color to find its required set. Trim by internal paths.
For each applicable fixed entry enumerate every rainbow prefix to a
contact tail, every such contact and every simple retained suffix
inside the group to the exit tail. Test the last variable arc of each
walk against *all* rainbow paths to its head. The sets of candidate arcs
for different entries must be disjoint. There were 57,470 entry tests
and 6,232 network/coloring/representative choices with simultaneous
charges. Four such choices had disjoint palettes. No collision occurred.

These are directed tests of Lemma 4, without an optimality assumption.
For the disjoint palettes one can append four private two-arc x–y paths,
each with a fresh repeated color. This gives source degree 8 and deficit
10, so 3s = 6 < 7 in the directed count. Each new middle node is its own
untouched group reachable by a fixed arc. No existing charge changes.
This observation does not assert optimality of a coloring on a host.
