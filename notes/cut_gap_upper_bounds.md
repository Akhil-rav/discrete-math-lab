# Upper estimates from changing color representatives

Working arguments by Codex for review, using [these definitions](cut_gap_bounds.md).
The host is any finite loopless regular bipartite multigraph of positive
degree $k$ with at least two vertices per part. These bounds concern
unrestricted cut covers. They do not give a constant below two uniformly
in $k$.

## A bound using the cheapest cuts seen by each matching

Let $b$ be the maximum over perfect matchings of the minimum size of a
balanced boundary hitting that matching at least twice. A balanced shore
contains equal numbers from each part. Taking a left and a right vertex
from different matching edges gives $b\le2k$.

**Claim.** Writing $D=\tau$,

$$
D\ge k-1+b/2,\qquad
\frac{\gamma}{\tau}\le\frac{2k-1}{k-1+b/2}.
$$

For any factorization into $k$ perfect matchings (by Hall), each
factor needs a repeat, so $D\ge k$. A two-vertex shore on the same
side covers everything at cost $2k-1$. Assume $D\le2k-2$, since
otherwise the bound follows immediately.

Keep one edge per color, deleting a set $A$ of $D$ edges. The kept
graph has no perfect matching. In one deficient original component
choose left vertices and their kept neighbors giving a Hall violation.
Their union $X$ has all forward exits (left inside to right outside)
deleted. The difference in directional exit counts equals $k$ times
the part imbalance, hence this imbalance is exactly one. Write the
forward and reverse counts as $k+a,a$. Fix one such shore for each
keeper choice. Its boundary $C$ satisfies

$$
|C\mathbin{\triangle} A|=(D-k-a)+a=D-k.
$$

Changing one keeper changes $A$ by two edges. Thus consecutive
boundaries have symmetric difference of size at most $2(D-k)+2$.
It is the boundary of the symmetric difference of the shores. That
shore has even imbalance and its boundary has size below $2k$, hence
it is balanced.

One must also control edges that cross both boundaries in opposite
directions. Use $U=X\setminus X'$ separately. Its forward exits to
vertices outside $X$ are forward exits of $X$ but not of $X'$, hence
at most $D+1-(k+a')$, since the two forward sets lie in $A\cup A'$.
Its forward exits into the intersection are reverse exits of $X'$,
at most $a'$. Thus $U$ has at most $D+1-k$ forward exits.
Its reverse exits from outside $X$ number at most $a$.
Those from the intersection are forward exits of $X'$ but not $X$,
at most $D+1-(k+a)$. Both counts are below $k$, so $U$ is balanced
with boundary size at most $2(D-k+1)$. The same holds for
$X'\setminus X$.

All nonempty boundaries of these differences cover every matching.
A matching missed by them avoids them altogether by balance. Thus for
each matching edge its endpoints change membership in the same way
at every step. In particular the set of forward matching exits is
constant across keeper choices. There is at least one such exit by
imbalance, yet any edge can be kept, a contradiction. This proves the
claim. For edge connectivity at least $k$ it gives $b\ge2\lceil k/2\rceil$
and a ratio bound tending to $4/3$ on that subclass.

## A universal estimate at deficit one above degree

**Claim.** If $D=k+1$ then $\gamma\le k+5$.

For $k\le6$ use the two-vertex cover. Assume $k\ge7$. Call a pair
partnered if no perfect matching separates it. Any edge set meeting
all perfect matchings evenly is a cut (possibly empty). Indeed for
each even cycle, including a parallel digon, start with one copy of
each graph edge and add and subtract one alternately around the cycle.
Both regular multisets factor into perfect matchings of the original
graph. Comparing parities shows even intersection with each cycle.
Path parities from a root in each component now color vertices in two
parts whose boundary is the given set. In particular partnered pairs
are cuts.

In a factorization, a color occupying $p$ factors contributes $p-1$
to the difference between total deficit and the sum of within-factor
deficits. Thus at most one class splits, and then into just two factors.
Every factor needs a collision. There are at least $k-1$ nonsingleton
classes, so their total excess over size two is at most two.

* With $k-1$ such classes, splitting must produce two collisions.
  This rules out two triples and forces a quadruple split $2+2$.
  All other pairs stay together. Every matching belongs to a
  factorization (factor the regular remainder), so all repeated classes
  meet every matching evenly and already give a disjoint cut cover.
* With one triple and $k-1$ pairs, splitting a pair would leave at
  most $k-1$ collision-bearing factors. Hence all pairs are partnered.
* With pairs alone, call a pair active if some matching separates it.
  Each matching separates at most one pair, by extending to a
  factorization. We show below that at most two pairs are active.

### Why three active pairs cannot coexist

Select three and vary only their keepers. Each of the eight choices
has a Hall boundary $C$ as above, differing from its deletion set by
one edge $z$. For each selected pair take a matching separating it.
On this matching the parity of the intersection with $C$ is odd.
Consequently the membership bit of $z$ in this matching toggles exactly
when that pair's keeper changes. The eight $z$ edges are therefore
distinct and labeled by the eight different three-bit strings.

The symmetric difference of the four boundaries on any square face
consists exactly of the four corresponding $z$ edges, since every
deletion cancels. Thus all six faces are cuts. They span dimension
four over the binary field: their indicators are the three coordinate
functions and their complements, spanning the constant and the three
independent coordinates.

Contract the components remaining after deleting the eight edges,
keeping the eight edges. No edge becomes a loop since each is in a
face cut. The resulting cut space has dimension at least four, so there
are at least five nonisolated vertices (a cut is determined by vertex
bits up to a constant on each component). Every nonisolated vertex
has degree at least four. Indeed its star is a boundary of size at
most eight in the original graph. If its size were below four, degree
counting would make it balanced, hence of size two. But no two of
the eight edges are partnered, by the distinguishing bits. This would
require at least twenty incidences on eight edges, impossible.

### Turning the remaining collisions into cuts

Retain all partnered pair cuts. For a swap of keepers in one class,
$C\triangle C'$ is balanced of size at most four. When nonempty it
contains at least one of the two swapped edges: otherwise both
single-edge corrections would be needed to cancel them, leaving the
empty set. If it has size four it contains both. Any matching using
one contained edge is covered by balance.

If a swap has $C=C'$, the orientations agree: the boundaries are
supported in one connected component, and only one of complementary
shores has imbalance one there. A common size $k+2$ boundary would
force the same $k+1$ forward deletions, impossible. A common size $k$
boundary equals the intersection of the deletion sets, all forward.

With two active pairs the four correction edges on their square
are distinct by the same membership-bit argument. For either axis
at least one parallel swap has nonempty difference, since an empty
difference requires the two correction edges to be precisely the two
swapped ones. Choose one nonempty difference per axis. With just one
active pair, an empty difference would make the common boundary
consist of one edge from each passive pair. Every matching would then
already be covered by those pairs. Otherwise take the nonempty
difference. Thus with $q\le2$ active pairs the cost is at most
$k+1-q+3q\le k+5$.

With a triple, fix the other keepers and consider its three choices.
If all three differences are nonempty, together they contain at least
two distinct triple edges, since each meets its swapped pair. Choose
at most two differences containing two distinct edges. Every escaping
matching uses at least two triple edges and is covered. If the swap
between $a,b$ gives empty difference, the common boundary consists
of the third triple edge $c$ and one edge from each partnered pair.
Every escaping matching therefore uses $c$. The boundary for keeping
$c$ must differ because it cannot have $c$ as a forward exit and a
common boundary would have the same orientation. Its difference
from the common boundary meets both $\{a,c\}$ and $\{b,c\}$,
so contains $c$ or both $a,b$. Either way it covers every escaping
matching. The cost is at most $k-1+6=k+5$.

## Consequence and limit

If $D=k$, the factor count forces $k$ pairs with none split, hence
$\gamma=k$. For $D\ge k+2$ use the two-vertex bound. Combining
the cases gives, for every $k\ge2$,

$$
\frac{\gamma}{\tau}\le
\max\left\{1,\frac{\min(k+5,2k-1)}{k+1},\frac{2k-1}{k+2}\right\}.
$$

In particular for $k\ge8$ the bound is $2-5/(k+2)$. It still tends
to two. The Hall differences give many small cuts, but bounding each
cut does not bound their total cost. The cube proof uses a single
correction edge per keeper choice, which fails at larger deficits.
No universal ceiling of $4/3$ follows here.

These are handwritten arguments developed by Codex for review.
No claim of priority or formal verification is intended.
