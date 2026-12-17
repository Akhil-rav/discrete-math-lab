# Two covers for the same exit tails

[Self-contained manuscript](../papers/sharp_cut_cover_ratio.pdf) | [LaTeX](../papers/sharp_cut_cover_ratio.tex)

The manuscript proves the sharp supremum for both unrestricted and
edge-disjoint covers. These notes record the development of the proof.

Working proof by Codex for review, following Akhil Ravuri's question about
the sharp ratio. Use [the uniform bound setup](uniform_bound.md), including
its singleton matching lemma, and [the trimming step](representative_switches.md).
No connectivity or simplicity assumption is required.

**Claim.** For a finite $k$-regular bipartite multigraph with $k\ge1$
and at least two vertices per side, put $s=\tau-k$. Then
$\gamma\le\min(2k-1,k+3s)$, hence $\gamma/\tau<3/2$.

Here $\tau$ minimizes the number of edges minus the number of colors
used, subject to every perfect matching repeating a color. Parallel
copies are distinct. For $\gamma$, a nonempty full shore boundary $C$
costs $|C|-1$ and covers matchings meeting it at least twice. Minimize
the total cost over covers of all perfect matchings, allowing overlaps.

A shore of two left vertices gives $2k-1$. If $3s\ge k-1$ this suffices.
Recall $s\ge0$ by counting repeats in a factorization. For $k=2,s=0$,
each component is an even cycle, allowing digons. On any cycle of length
at least four take two edges from each alternating matching, forming
two pairs. Each pair is a boundary (take the intervening vertex interval)
and together they cover at cost two. If there are only digons, retaining
one edge per color deletes only two edges. Unless these isolate a digon,
the retained edges give a rainbow perfect matching. If they do isolate
one, switch one deleted edge into the selection in place of its color
representative elsewhere. Now every digon retains an edge, again a
contradiction. Thus we may assume $k\ge3$ and $3s<k-1$, giving
$2s\le k-2$.

The idea is to count the price of combining groups twice. When few
groups need combining, the first cover is cheap. When many do, a
larger shore lets us charge their incoming arcs to edges that have
become internal and dropped out of the boundary.

## Notation and the first cover

Contract a globally singleton matching of size $n-1$ in an optimal
avoiding coloring as in the singleton lemma. In the resulting directed
graph take the rainbow-reachable set $R$ from the free source $x$.
It excludes the free sink. There are $q$ exits and $q-k$ entries.
Inside $R$ keep one representative per color to get $H$, deleting
$h$ arcs. Each exit color occurs internally, so $q+h\le k+s$.
Call the arcs of colors occurring more than once **inside** $R$
variable, and the remaining internal arcs fixed. There are at most
$2h$ variable arcs, counting kept and deleted copies together.

Write $U$ for the vertices unreachable from $x$ in $H$. On the
reachable vertices use the maximal required sets trimmed back to their
exit tails as in the trimming step. Call these disjoint groups $D_i$,
$i=1,\ldots,t$. They contain every reachable exit tail, each contains
at least one, and each has at most one incoming retained arc from
reachable vertices outside itself. Put $a=q-t$. At most $a$ groups
contain more than one exit, counting exits by tail with multiplicity.

When $U$ is empty the groups alone give cost at most
$t+2(h+q-k)\le k+3s$. Otherwise call a group touched if it receives
any arc from $U$, and write $m$ for their number. Put $M$ equal to
$U$ together with all touched groups. The first cover uses $M$ and
the untouched groups. These are disjoint sets of internal nodes but
their boundaries may overlap. Every perfect matching traces a path
that visits an exit tail, so some boundary is hit at least twice.
Each set is balanced and has positive boundary by reachability in $R$.
The total incoming count is at most $t+h+q-k$, giving cost at most

$$
2(t+h+q-k)-(t-m+1)\le k+3s+m-a-h-1.
$$

We now give a second estimate with the opposite dependence on $m$.

## Fixed paths and the second cover

Let $P$ be the vertices reachable from $x$ by fixed arcs inside
$R$ avoiding $M$. Start with $R\setminus P$ and absorb **whole**
untouched groups meeting it. Call the resulting set $W$, and let $l$
be the number of groups absorbed in this additional step.
Use $W$ and the $t-m-l$ remaining untouched groups. As before these
sets cover all exit tails, have positive boundaries and exclude $x$.

Count entries to all these sets. External entries cost at most $q-k$.
Fixed arcs entering a remaining group cost at most one per group,
since $U$ has no contacts there. Fixed arcs entering $W$ start in
$P$, so they must end in $M$ or an additionally absorbed group:
a fixed step outside $M$ would stay in $P$. Entries to the additionally
absorbed groups cost at most $l$. None can enter $U$ directly.
There is at most one fixed entry per touched group, and at most $a$
such entries to groups with multiple exits.

**Charging claim.** Each fixed entry from outside $W$ to a touched
single-exit group can be assigned a distinct variable arc internal to
$W$. Thus these entries and all variable entries in the second cover
together cost at most $2h$ in the incoming count.

To prove this, let $f$ be such an entry and $i$ the only exit of
its group. The maximal required set before trimming was generated
by the representative of $i$: the tail of any generating exit stays
in the group. Its representative is $f$, since it must be used to
reach the exit tail, and it enters the maximal set from outside.
Indeed on a simple retained path its tail is reachable without it
and its head requires it by concatenation. The segment from that head
to the exit tail stays in the set (otherwise bypass $f$) and survives
trimming. Uniqueness of the retained entry proves the assertion.
In particular $f$ is the only internal arc of its color.

Follow a rainbow path to the start of a contact from $U$, then the
contact and a retained path inside the group to the exit tail. Let
$d$ be the last variable arc of this walk. It exists since the
rainbow prefix reaches $U$. Its fixed suffix avoids $f$: the part
before the contact, if present, stays in $U$ by unreachability,
the contact starts in $U$, and the rest lies inside the group.
The head of $d$ is in $M$ by the same description.

Every rainbow path in $R$ to the head of $d$ must use $f$. Otherwise
append the fixed suffix. Any repeated color would be a repeated
identical arc, so erasing cycles leaves a rainbow path avoiding $f$
to the exit tail, which could cross exit $i$, a contradiction.
The tail of $d$ cannot be in $P$, since a fixed path there avoiding
$M$ followed by $d$ would avoid $f$ and be rainbow after cycle erasure.
Thus $d$ lies entirely in $W$.

Finally, if two distinct fixed entries were assigned the same $d$,
take a rainbow path in $R$ to its head. It must use both entries.
Replace the prefix before the later entry by a fixed path in $P$ to
its tail, possible since both entries start outside $W$. The new
walk avoids the earlier entry. Again a repeated color across the
join can only be the same arc, so cycle erasure contradicts necessity
of the earlier entry. This proves injectivity.

Before counting savings from the additional absorptions, the second cover costs at most

$$
2(q-k+t-m-l+l+a+2h)-(t-m-l+1)
\le k+3s+h+a-m+l-1.
$$

There is one last saving. For each of the $l$ additionally absorbed
groups, either no fixed entry from outside $W$ was counted for it (save one in the incoming
count) or it has an internal variable arc. Indeed in the latter case
the entry starts outside $W$, so its head lies in $P$. Every node
of that group can be reached inside the group from the entry head:
on a simple retained path to the node take the last entry, necessarily
that unique arc. To reach a node outside $P$ along this segment
requires a variable arc because this group avoids $M$. These internal
arcs are distinct and disjoint from the charged arcs whose heads lie
in $M$. Each accounts for one unused slot in the $2h$ allowance.
Subtracting $2l$ from the displayed cost gives at most
$k+3s+h+a-m-l-1$, as required.

## Consequences

For nonempty $U$ the two estimates average to at most $k+3s-1-l/2$.
Using the cheaper cover, and including the earlier cases, proves
$\gamma\le\min(2k-1,k+3s)$. Therefore

$$
2\gamma-3\tau\le\min(k-2-3s,3s-k)\le-1.
$$

In particular at degree 21 with $\tau=27$ we have $\gamma\le39$,
excluding both configurations that would require 41. Combined with
[the branching construction](branching_gap.md) for $k=3r+3$,
$r\ge2$, the ratios $(6r+3)/(4r+3)$ show that the supremum is $3/2$
even for connected simple regular bipartite hosts with varying degree.
No individual host attains it.

## Disjoint boundaries

The node sets in each of the two covers are pairwise disjoint before
taking boundaries. Whenever two such sets have $j\ge1$ edges between
them, merge them. The cost drops by $2j-1$ because the $j$ edges
were counted twice and one cut discount is lost. Every set remains
reachable from outside, and every matching path still meets the union
of the selected sets. Its endpoints are outside, so some boundary
is hit at least twice. At termination no edge joins different sets,
which makes the boundaries edge-disjoint. The fallback two-vertex
bound uses one cut. For degree two, take a pair from each alternating
matching of a cycle of length at least four, as in the manuscript.

Thus $2\delta\le3\tau-1$ as well. This uses the path property of
the constructed covers and does not prove $\gamma=\delta$ generally.

## Reproduction and scope

Run `python -B experiments/check_two_covers.py` from the repository root.
Compare with [the recorded rows](../results/check_two_covers.txt).
The checker determines required arcs by intersecting all simple paths
to each vertex. For both covers it counts actual boundary sizes and
tests every source-to-sink path. For a charged entry it checks all
rainbow paths to candidate heads and verifies that the candidate
sets are nonempty and mutually disjoint.

The first seven networks use all edge partitions (733,487 total).
The last three use one specified coloring each. In these rows,
characters give colors in path order followed by the extra cycle.
The columns after the name count partitions, avoiding partitions,
representative selections, selections with nonempty $U$, fixed entries
requiring charges, additional absorptions and additional absorptions
with a counted fixed entry. The final column counts merges across all
covers tested. The checker explicitly tests disjointness, cost and path
coverage after merging. These finite tests cover the directed
step only. Two separate Codex reviews found no gap in the hand argument.
External mathematical review remains pending. No Lean verification
of this theorem or priority claim is implied.
