# Lean proofs for the sharp cut-cover ratio

[Manuscript](../../papers/sharp_cut_cover_ratio.tex) · [Compiler output](output.txt) · [Run checks](check.py)

Lemma 2, the directed charging result in Lemma 4 and the directed cover
argument in Lemma 3 have Lean proofs. **The sharp graph ratio still lacks
an end-to-end Lean proof.** Codex wrote and compiled these modules.
The statements below describe where additional hypotheses enter.

## Reproduce

Use a built Mathlib project with Lean `v4.37.0-rc1` and Mathlib revision
`31ce06eaadf4a200c0e1407c5f10953cf606b8f8`. From that project run

```sh
lake env python -B /absolute/path/to/discrete-math-lab/formal/sharp_ratio/check.py
```

The script uses only the Python standard library. It compiles the sources
in dependency order, putting local object files in a fresh temporary
directory. Every printed declaration must have no axioms or use a subset
of `propext`, `Classical.choice` and `Quot.sound`. The transcript is from
the pinned Windows toolchain. This is a check of the named declarations
and their dependencies. Read their types to see which inputs they assume.

## How to read Lemma 4

Start at `SharpRatio.Network.lemma4_graph` in [Charging.lean](Charging.lean).
The ambient graph has types for vertices, arc identities and colors.
Only the source, endpoints and coloring are used to restrict it to R.
Internal arcs are individual copies with both endpoints in R. An exit
is an ambient arc from R to its complement. A palette allows at most one
arc per color. The proof of `reachable_iff` turns a palette walk into a
vertex-simple path with distinct colors and proves the converse.

The input K is any choice of one internal arc per internal color.
`chooseRepresentatives` also proves such a choice exists. The restriction
defines the exit relation afresh and proves that no rainbow path can
extend through an exit. The predicates below all refer to this restriction.

| Paper | Lean |
|---|---|
| Reachable in H, complement U | `Live`, its negation |
| Mandatory representative, trimmed set | `Requires`, `Trim`, `Group` |
| Maximal required set, contact from U | `Maximal`, `Contact` |
| M, P, W | `Merged`, `Free Merged`, `Wide` |
| Fixed entry charged by Lemma 4 | `Entry` |
| Variable arc internal to W with head in M | `Slot Merged Wide` |

`Entry` requires all exits from that group to have the same tail.
This includes the single-exit case and permits more than one exit at
that vertex. Multiplicities matter separately in the numerical exit count.
The theorem produces an injective assignment. It also proves the fixed
entry is required on every rainbow path to the assigned head. The proof
pulls forced usage backwards through fixed arcs. It never assumes that
the walk through the contact is rainbow.

[Groups.lean](Groups.lean) proves laminarity, disjointness of different
maximal groups and uniqueness of retained entries from reachable nodes.
`twoSlots` injects the disjoint sum of the Lemma 4 entries, the absorbed
groups' fixed entries and **all** variable arcs not internal to W into
two copies of the deleted arcs. This proves the relevant slot bound
without assuming the assignment. [Exits.lean](Exits.lean) proves that in
finite networks every reachable exit tail lies in a maximal trimmed group
and that both proposed shore systems contain every exit tail.

## Hall deficiency and cover counts

[Hall.lean](Hall.lean) uses Mathlib's finite Hall theorem with dummy
right vertices. Parallel edges remain distinct elements of the edge
type. [Budgets.lean](Budgets.lean) proves the color-class identity,
the bound on nonsingle edges and the deficit budget for exits assuming
the indicated set inclusions and representative conditions.

In [Assembly.lean](Assembly.lean), `singletonNear` combines the first two
steps. If the two endpoint maps have constant fiber size k ≥ 3, the
deficit is k+s and 2s ≤ k−2, there is a matching of globally unique
colors of size at least n−2. This statement does not require avoidance.
The last unit of deficiency matters. On two disjoint triple-edge bundles,
give each bundle colors A, B, C. The deficit is three and there are no
single edges, but two different colors give a rainbow perfect matching.
[Avoidance.lean](Avoidance.lean) proves `SharpRatio.singletonAlmost`.
Under the same numerical hypotheses, if no perfect matching is rainbow,
there is a matching of exactly n−1 globally single edges. No connectedness
or simplicity assumption is needed. The two parts are indexed separately
by the same finite type. The proof uses Hall sets in place of alternating paths.

1. Suppose a left set has deficiency two. Taking the complement of its
   neighborhood gives a right set of deficiency two. On each side,
   [Regions.lean](Regions.lean) finds the least such set. Two vertices
   in it are incompatible if equal or if some deficiency-one set misses both.
2. [Repair.lean](Repair.lean) shows that adding two links differing in
   both compatibility classes repairs every Hall inequality. A deficiency-two
   set gets both new neighbors. A deficiency-one set missing a vertex of
   the least set becomes deficient by two on taking their union, so both
   new targets are outside its neighborhood and at least one tail lies
   inside. Otherwise both tails lie inside and the dual classes prevent
   both targets from already being neighbors.
3. [Completion.lean](Completion.lean) now forces equal link colors.
   [Factors.lean](Factors.lean) constructs a perfect-matching factorization.
   [Incidence.lean](Incidence.lean), [CountFactors.lean](CountFactors.lean)
   and [Links.lean](Links.lean) count the factors with exactly two
   nonsingle edges and show how they supply compatible link pairs.
   [LinkGrid.lean](LinkGrid.lean) restricts the color budget to those
   links and applies [Grid.lean](Grid.lean) to rule out deficiency two.

[Contraction.lean](Contraction.lean) identifies each matched right endpoint
with its left partner and sends the free right endpoint to a separate sink.
The directed graph retains loops. For any singleton matching of size n−1
under avoidance, no palette reaches the sink and every perfect matching
supports a walk there. The proof uses a deficient Hall set to obstruct a
palette walk and counts reachable endpoints for the converse. This ambient
network uses only endpoints and colors. The restricted network and exit
labels use restrictR and chooseRepresentatives in Charging.lean.

[First.lean](First.lean) and [Second.lean](Second.lean) classify internal
entries into the proposed shores. [Sums.lean](Sums.lean) counts these
entries without duplication and proves that groups containing multiple
exit tails number at most q−t. Use exit **arc copies** for the index X,
with a map to their tails. Different exits with one tail do not need
separate charges. With h deleted arcs, t maximal groups, u untouched
groups and v surviving groups, the internal entry sums are bounded by

* t + h for the merged region and untouched groups,
* v + (q−t) + 2h for the enlarged region and surviving groups.

The conditional theorem `directedBound` uses both sums to derive
δ ≤ k+3s. Its inputs include the exit budget and the two inequalities
comparing δ with the costs calculated from the actual entry sums.
Those inequalities count one additional shore and are intended for
nonempty U. The separate theorem `liveBound` omits that discount.
Still required are the link from the contracted graph to the budget,
the count of external entries by degree balance, and the construction
of both partitions as inputs to the directed covering theorem.

## Other results and remaining interfaces

* [Merging.lean](Merging.lean) and [PathCover.lean](PathCover.lean) use
  actual finite edge boundaries. Given a partition of reachable balanced
  internal vertices and arc sets supporting source-to-sink walks through
  their union, `SharpRatio.Merging.lemma3` gives nonempty pairwise
  edge-disjoint boundaries with two hits and the sum-of-entry-costs bound.
  It remains to prove the walks visit the required union of shores.
* [Bounds.lean](Bounds.lean) derives the upper estimates from the two
  counts, degree and star bounds and the cycle case. The proof of
  `sharp_supremum` takes a set of real numbers with a strict upper bound
  and the specified family of ratios as hypotheses. The formalization
  still needs to construct the two finite partitions and complete the graph-level derivation of
  `CoverCounts` from the graph, including the exit and deletion budgets.
* [Weights.lean](Weights.lean) checks the nine-arrow unsplit module,
  several counting inequalities and the double count over finite indexed
  covers. Duplicate cuts may use different indices. The actual witness
  matchings, global decomposition and complete per-cut inequality for the
  constructed graph are still needed.
* [Rounding.lean](Rounding.lean) proves the split classification, parity,
  two-hit preservation and lower-bound transfer for lists of incidence
  rows under the given crossing identities and inequalities. An empty
  projected boundary contributes zero and cannot cover anything. The
  expansion graph, projection and existence of lifts, derivation of the
  row hypotheses and iteration are still handwritten.

The finite Python searches in [the stress audit](../../results/ratio_stress.md)
are separate checks. No search output is assumed by the Lean proofs.

## From the restricted graph to cover costs

[Balance.lean](Balance.lean) proves that a shore containing the free source and excluding the sink has exactly k more outgoing than incoming arcs. [ExitBudget.lean](ExitBudget.lean) counts individual exit copies and bounds their number plus the deleted internal arcs by the coloring deficit. [Restricted.lean](Restricted.lean) follows a walk to its first exit and locates that exit tail in each proposed system of shores.

[Cost.lean](Cost.lean) proves the cost inequality for a partition satisfying the hypotheses of the directed cover lemma. Each external entry can enter at most one part. To apply this bound to the original graph, the two specific families still need their ambient partitions, cardinalities and internal entry sums identified, and the resulting directed cuts need to be realized as shore boundaries of the bipartite graph.