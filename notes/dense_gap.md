# Spreading the exits gives ratios approaching 4/3

Working proof for review. The parameters and the two expansion arguments
are in [Cut gap bounds](cut_gap_bounds.md). Codex developed this construction,
proof and finite check in response to Akhil Ravuri's question about the
ratio. The argument has not been independently refereed or formalized.

**Claim.** Let $r\ge1$, $k\ge2r+3$ and $t\ge0$ be integers. There is a
connected simple $k$-regular bipartite graph on $k^2+k+t(k-1)$ vertices
per part with

$$
\tau\le k+r,\qquad \gamma=\delta=k+2r.
$$

If also $k\ge r+6$, then $\tau=k+r$. In particular $(k,r)=(11,4)$
gives $(15,19,19)$ on 132 vertices per part at $t=0$. Along $k=2r+3$
with $r\ge3$ the ratio is $(4r+3)/(3r+3)$, tending to $4/3$.
It exceeds $5/4$ exactly when $r>3$ along this sequence.

Recall that $\tau$ minimizes the edge count minus the number of colors
used subject to every perfect matching repeating a color. For $\gamma$
we cover the perfect matchings by nonempty full shore boundaries, each
costing its size minus one and covering a matching when at least two of
its edges belong to the matching. For $\delta$ the cuts must also be
pairwise edge-disjoint.

## Construction

The earlier four-vertex core admitted a cheap cut grouping many exits.
Here we route the edges of a complete bipartite graph through gadgets.
A shore separating two or more core vertices from two or more others
must then pay for at least $2k-2$ crossings before witness weights matter.

Start with $K_{k,k}$ on left vertices $x=y_0,y_1,\ldots,y_{k-1}$
and right vertices $v_0,\ldots,v_{k-1}$. For each $0\le i<k$ replace
$xv_i$ by a path $xw_i,z_iw_i,z_iv_i$ in edge notation, with new left
vertex $z_i$ and right vertex $w_i$. For each $i<r$ also remove
$y_{i+1}v_{i+1}$ and add $y_{i+1}w_i,z_iv_{i+1}$. Use a total of
$k-2$ parallel internal copies of $z_iw_i$ in these special gadgets and
$k-1$ in the remaining ordinary gadgets. The edges joining a gadget to
the core are its ports.

The resulting base has $2k$ vertices per part. Every old incidence
was replaced once, and the one or two ports at each new vertex restore
degree $k$. Each removed core edge has its own path using a distinct
internal copy. Together with untouched edges these give edge-disjoint
routes for all $k^2$ original edges. This also proves connectedness.

Color $xw_i$ together with every exit from $z_i$ to the core, separately
for each $i$. Give all remaining edges fresh distinct colors. The
deficit is $(k-r)+2r=k+r$. When $x$ uses $xw_i$, the matching must use
one of those exits. The whole-gadget cuts therefore also cover, are
disjoint, and cost $T=(k-r)+3r=k+2r\le2k-3$.

## A lower certificate for all cut covers

For each $i$ take the matching using $xw_i,z_iv_i$, an internal copy
in every other gadget, and a matching of the remaining core. The last
graph is $K_{k-1,k-1}$ minus a partial matching. It has a perfect
matching: complete the missing pairs to a permutation and use a cyclic
shift. Give this witness weight one for ordinary $i$, three for special
$i$. Total weight is $T$.

Consider a nonempty boundary of size at most $T$ (larger cuts pay for
all witnesses). If the smaller core side has $m$ vertices, $2\le m\le k$,
with $a$ left and $b$ right, the routes give at least
$km-2ab\ge km-m^2/2\ge2k-2$ crossings. Complement the shore so it
therefore contains zero or one core vertex.

With no core vertex, each split gadget contributes exactly $k$ edges,
so at most one splits. Every gadget wholly inside contributes its two
or four ports. A witness whose gadget is not wholly inside has at most
one hit: only the split gadget can contribute, through one internal
copy or at most one active port. Thus the wholly inside gadgets pay
for the covered weight with at least one unit to spare if any are
present. Otherwise the covered weight is zero.

With one core vertex alone the size is $k$. Moving a whole gadget in
adds $p-2b$ crossings, where $p$ is its port count and $b\in\{0,1\}$
is the number incident to that vertex. Moving just one gadget vertex
in adds at least $k-2$ since it has at most one edge to the lone vertex.
These increments add because different gadgets are nonadjacent. Thus
no gadget splits. A witness whose gadget stays outside has exactly one
hit, as all other gadgets use internal edges. For an inside gadget
incident to the lone vertex there are two possibilities. If its witness
uses that incidence, the other active port is the only hit. Otherwise
the witness crosses both active ports and has one other hit. For an
ordinary gadget both ports are active, so an incident ordinary gadget
never charges weight. A nonincident ordinary costs two extra crossings
for weight one. Each special costs at least two extra crossings for
weight at most three. Hence size minus covered weight is at least
$k-r\ge1$.

Summing the cost inequalities charges every witness at least once,
even with overlaps or repetitions. This gives $\gamma\ge T$, proving
both cut equalities on the base.

## Exact coloring deficit when $k\ge r+6$

Suppose an avoiding coloring has deficit at most $D=k+r-1\le2k-7$.
Call all edges other than the internal bundles external, and let $e$
be their deficit. Exposing more edges costs one per previously seen
color occurrence.

No perfect matching can have a rainbow external part. Otherwise the
inactive bundles cannot be completed with distinct colors avoiding
that part. By Hall, some $m$ such bundles have at most $m-1$ colors
outside it. They cost at least $m(k-2)-(m-1)$ after the external
edges, already too much for $m\ge2$. Thus a whole bundle is blocked.
Every rainbow external part must block the same bundle, as two would
cost $2(k-2)>D$. Its fixed color appears in every rainbow external
part. Partition the regular base into $k$ perfect matchings by repeated
applications of Hall. Counting one repeat within each nonrainbow
external part and one across all but the first rainbow part gives
$e\ge k-1$. But the blocked bundle gives $e\le D-(k-2)<k-1$.

Now take two differently colored active ports $xw_i,z_iv_j$ of a
single gadget, if such a choice exists. Put $n=k-1$. In the remaining
core square, delete the two forbidden colors and retain one representative
of every other available color. At most $D\le2n-5$ present edges are
deleted: expose the two ports first, then the square. Every choice
fails to have a perfect matching by the preceding paragraph.

A Hall rectangle of dimensions $a$ by $n+1-a$ with smaller dimension
$b\ge2$ requires deletion of at least $b(n-b)$ present edges since the
missing edges are a partial matching. This is at least $2(n-2)$ as
$2\le b\le n-2$. Thus some row or column is isolated. Two distinct
stars together contain at least $2n-3$ present edges, so the isolated
vertex is unique and cannot change on exchanging one representative
(the two deletion sets together have size at most $2n-4$). All choices
are connected by single exchanges. Every allowed edge can be retained,
so this entire star has only the two forbidden colors.

Consequently the untouched core edges alone have deficit at least
$(n-1)-2=k-4$. Also, exposing all core edges first, **every** gadget
costs at least one repeat: if its $x$ port and primary exit had two
distinct colors absent from the core, the same star argument would
force a nonempty core star with those absent colors. This gives total
deficit at least $2k-4>D$. Hence no differently colored active pair
exists. The forced monochromatic groups already cost $k+r$, the final
contradiction.

## Simple graphs and finite checks

Expand each $z_i$ by the complete port block of the
[expansion proofs](cut_gap_bounds.md). This separates all parallel
copies. Every replacement adds $k-1$ vertices per part and preserves
regularity and connectivity. The cut rounding proof applies since
$T\le2k-3$, with no disjointness requirement after rounding. The
one-vertex lemma preserves the exact deficit when proved above, since
$k+r\le2k-3$. The upper coloring always lifts. Further single-vertex
expansions preserve simplicity and give the stated orders.

Run `python -B experiments/dense_gap.py` for the [recorded rows](../results/dense_gap.txt).
Columns are degree, special count, displayed deficit, cover cost,
shore representatives with at most one core vertex inside, all nonempty
shore representatives up to complement, and minimum cost minus covered
weight. The last two counts of shores are represented counts, not loop
iterations. The checker verifies routes and prunes larger core splits
by their crossing count. For a fixed total number of splits, each
witness takes exactly one internal hit in each other split gadget.
This makes size minus covered weight additive over gadgets plus the
direct core size. Dynamic programming keeps the minimum and multiplicity
of represented assignments by split count and nonempty flag. It does
not optimize colorings or verify the simple lift.
At degree five a separate direct scan of all 524,287 nonempty shores
up to complement checks the minimum against the recurrence.
