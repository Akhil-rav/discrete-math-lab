# How much can a cut restriction cost for rainbow perfect matchings?

[Self-contained manuscript](../papers/sharp_cut_cover_ratio.pdf) | [LaTeX](../papers/sharp_cut_cover_ratio.tex)

The manuscript proves the sharp supremum for both unrestricted and
edge-disjoint covers. These notes record the development of the proof.

See [the two-cover proof](two_covers.md) for the sharp $3/2$ supremum of $\gamma/\tau$ and the resolution of the degree-21 cases.

A color class can force a collision in a perfect matching by containing
two of its edges. What changes if we insist that each such class be the
boundary of a vertex set? The construction below uses triples of edges
where a natural boundary needs four. A second, cheaper cover limits how
often this saving can accumulate.

**Working result for review.** Codex developed the arguments and generated
the finite checkers with Akhil Ravuri's research direction. The proofs below
are hand arguments awaiting independent review. No priority claim is made.

The [uniform bound](uniform_bound.md) gives a working proof that the
unrestricted ratio is strictly below 8/5 for each host.
The [branching construction](branching_gap.md) gives ratios approaching
3/2, exceeding 4/3 already at degree nine. See the
[proof review](../results/ratio_proof_review.md) of the earlier estimates.
The [dense-core construction](dense_gap.md) improves the limiting
ratio to 4/3. See also [upper estimates](cut_gap_upper_bounds.md)
for arbitrary regular bipartite hosts.

## Parameters and result

Count parallel edges separately. For an arbitrary edge coloring its deficit
is the edge count minus the number of colors used. Write $\tau$ for the
minimum deficit subject to every perfect matching repeating a color.
A cut is a nonempty full shore boundary. It costs its size minus one and
covers a matching if they share at least two edges. Minimize total cost
over finite families covering every perfect matching to obtain $\gamma$,
or require pairwise edge-disjoint cuts to obtain $\delta$. Empty feasible
sets have minimum infinity. Making each cut monochromatic, merging colors
on overlaps, costs at most the sum of the cut costs, so
$\tau\le\gamma\le\delta$.

**Proposition.** For integers $r\ge1$, $k\ge r+3$, $t\ge0$, set
$h=\lfloor(k-r)/2\rfloor$, $j=k-r-h$ and $s=\min(r,h-1)$.
There is a connected simple regular bipartite graph of degree $k$ with
$k^2+k+1+t(k-1)$ vertices per part satisfying

$$
\tau=k+r,\qquad \gamma=\delta=k+r+s.
$$

Thus the gap is exactly $s$ throughout the construction. In particular
$k\ge3r+2$ gives gap $r$. At degree eight, $r=2$ and $t=0$ give
$(10,12,12)$ on 73 vertices per side. At the other endpoint $k=r+3$
the two parameters agree at $2k-3$.

For fixed $k\ge5$ the largest saving $s$ from these displayed
certificates is $\lfloor(k-2)/3\rfloor$. Indeed $s\le r$ and
$2s+2\le k-r$, with the bound attained by choosing $r=\lfloor(k-2)/3\rfloor$.
The same choice maximizes the ratio: up to this point $r/(k+r)$
increases, then $s$ cannot increase while $k+r$ increases. These
optima concern this family only. Along
$k=3r+2$ the ratio is $(5r+2)/(4r+2)$, tending to $5/4$.

## Construction and upper bounds

Write each gadget vertex pair in left-right order. Start with left vertices $x,y$ and right vertices $u,v$. Use $j$ parallel
copies of $yu$ and $h$ of $yv$. Add $h$ ordinary gadgets aimed at $u$
and $j$ aimed at $v$. A gadget aimed at $d$ has new vertices $L,R$,
$k-1$ parallel internal edges, and ports $xR,Ld$. Add $r$ special gadgets,
each with vertices $z,w$, $k-2$ parallel internal edges, and ports
$xw,yw,zu,zv$. The two old left vertices and two old right vertices each
have $k-r$ nonspecial incidences and $r$ special incidences. Every new
vertex has degree $k$. Both ordinary target types occur, both $yu,yv$
occur, and each gadget attaches to the core, so the graph is connected. There
are $k+2$ vertices per part.

Use one color per ordinary port pair, one color per special triple
$\{xw,zu,zv\}$, and fresh singleton colors elsewhere. If a matching uses
$xR$, it also uses $Ld$. If it uses $xw$, then $z$ matches to $u$ or
$v$. Thus every perfect matching repeats a color with deficit $k+r$.
The whole-gadget boundaries give a disjoint cover of cost $k+2r$.

A second disjoint cover uses the shore consisting of $y,u$ and all special
gadget vertices, together with the boundaries of the ordinary gadgets aimed
at $v$. The core shore crosses $h$ copies of $yv$, one port at each
$u$-gadget, and two ports at each special gadget. All ports of the
$v$-gadgets lie entirely outside this shore, giving disjointness. A matching
that uses a $v$-gadget is covered by its two ports. Otherwise $x$ uses a
$u$-gadget or a special gadget, either of which supplies one crossing.
Furthermore, $v$ cannot be matched through an ordinary gadget. Such a
matching edge would require $x$ to use that same gadget. Therefore $v$
matches to $y$ or to a special left vertex inside the shore, providing a
second crossing distinct from the first. The cover costs $2h+2r-1+j$.
The cheaper displayed cover therefore costs $k+r+s$.

## Weighted lower bound

For each ordinary gadget aimed at $d$, take the witness through its two
ports, through $y d'$ with $d'$ the other target, and through one chosen
internal copy in all other gadgets. Give it weight one. For each special
gadget take the witness using $xw,zu,yv$, with one internal copy in each other gadget.
Give it weight $\lambda=2+s/r$, so $2\le\lambda\le3$. These witnesses
are distinct perfect matchings since each uses its own distinct edge at
$x$. Their total weight is $T=k+r+s$. Write $w(C)$ for the weight
of witnesses meeting boundary $C$ at least twice.

It suffices to check $0<|C|\le T$. Larger cuts have cost at least $T$.
Write $d=k-r\ge3$. We have $d-s\ge3$, since $s\le\lfloor d/2\rfloor-1$, so
$T\le2k-3$. Three split gadgets have at least $3(k-2)>T$ internal
crossings. Two split ordinary gadgets also exceed the budget. Two split
gadgets have at most one external crossing between them and the core,
and at least one of the two is special. If only one is special, the
internal crossings number at least $2k-3$, so that special gadget has
no external crossing. If both are special, at least one has no external
crossing. In either case that gadget forces $x,y$ to have the opposite
membership to $u,v$. Then every unsplit ordinary gadget contributes
at least one external crossing. There are at least $k-r-1\ge2$ such
gadgets, exceeding the remaining budget of at most one. Thus at most
one gadget splits. Use complementation to keep $x$ outside.

Choose distinct copies of the parallel core edges for the ordinary
witnesses, allocating each core edge to the unique ordinary witness
using that copy. The numbers of witnesses using $yu$ and $yv$ are
$j$ and $h$, so this allocation uses every core edge. For an unsplit
ordinary gadget let $b$ be its number of crossing ports and $c$ indicate
that its allocated core edge crosses. If no gadget splits, its witness
hits the cut $b+c$ times. If another gadget splits, the count is $b+c+1$.
In both cases its contribution $b+c-\mathbf 1_{\text{covered}}$ is
nonnegative. When $b+c=0$, its witness hits at most once.

If a gadget splits, every unsplit special gadget has local contribution
at least $1-\lambda$. If it crosses no port, the four core vertices
and both gadget vertices agree in membership, and its witness acquires
just one crossing elsewhere. Otherwise it contributes at least one
boundary edge and loses at most $\lambda$ in witness weight. A split
ordinary gadget contributes at least $k-2$ after subtracting its own
witness weight. A split special gadget contributes at least
$k-1-\lambda$. Indeed, if it contributes no crossing port, its witness
uses at most one crossing core edge, which leaves the full internal
contribution $k-2$. Otherwise it contributes at least one port in addition
to the $k-2$ internal copies. In both split cases the surplus is at least
$k-2-r(\lambda-1) = d-s-2\ge1$.

Suppose all gadgets are unsplit. If the four core vertices have other
than two inside, a special gadget either has at least three crossing ports,
or differs in membership from at most one core vertex. In the first case its
contribution is nonnegative. In the second case its witness's three
noninternal edges match those four core vertices and the two gadget
vertices, so at most one edge crosses. That also gives nonnegative
contribution.

If exactly two core vertices are inside, each special gadget contributes at
least $2-\lambda$. Write the core memberships of $y,u,v$, in that order.
For $011$, every ordinary gadget has $b=c=1$. For $101$, this holds
for the $j$ gadgets aimed at $v$, and for $110$ it holds for the $h$
gadgets aimed at $u$. The surplus is at least
$h+r(2-\lambda)=h-s\ge1$.
In the remaining nonzero patterns $001,010,100,111$, at least one target
type always has positive ordinary contribution. For $001$, a
$v$-gadget has $b=1,c=0$. For $010$, the same holds for a $u$-gadget.
For $100$, every gadget has $c=1$ and $b=0$ or $2$, giving
contribution at least one. For $111$ every ordinary gadget has $b=1,c=0$.
For the zero pattern, a nonempty cut requires some gadget inside. Any
such ordinary or special gadget contributes at least one, from its two or
four ports, respectively. This finishes the proof of $w(C)\le |C|-1$.

Summing over any cut cover charges each witness at least once and costs
at least $T$, including with overlapping cuts. Together with the cheaper
disjoint cover, this proves both exact cut-cover values for the base.

## Lift and induction

For any shore the difference between the two directional exit counts
is $k$ times the difference of its two part sizes, by degree counting.
Thus a boundary smaller than $k$ has balanced shores. Every matching
crosses a balanced shore equally often in both directions.

Splice in $K_{k,k-1}$ at a vertex by assigning a distinct port to each
incident old copy, with ports on the side of the replaced vertex. Each
internal vertex has degree $k$ and each port has $k-1$ internal
neighbors and one external neighbor. Connectivity is preserved by
replacing vertices with connected blocks and keeping the external edges.
The $k-1$ inner vertices must match different ports, so a perfect
matching uses exactly one external port in each block and every base
matching lifts by completing the remaining $K_{k-1,k-1}$ in each block.
External edges keep their colors, internal edges get fresh colors, and
whole-block shores preserve boundary edge identities and disjointness.

For the lower bound, discard useless cuts from a hypothetical cover of
cost less than $T$. Each remaining boundary has size at most $T$.
An unsplit shore projects with exactly the same hit count. For any split
block, orient by complementation for the count so that $p\le k/2$ of its
ports are inside and $q$ internal vertices are inside. The internal
crossing count is $(k-1)p+(k-2p)q$. Each split block costs at least $k-1$
internal edges. Hence at most one splits. In fact $p\ge2$ already
costs at least $2k-2$, while $p=0$ requires $q=1$ and $p=1$ forces $q\le1$. The possibilities are $(0,1)$,
$(1,0)$, and $(1,1)$. For $(1,1)$ the internal crossing count is
$2k-3$, so no external edge crosses. Rounding this block outside adds
the edge of its lone inside port and yields a one-edge base boundary.
Degree counting in a regular bipartite graph forces this shore to be
balanced, hence to have an even boundary. This excludes the third case.

Round the split block outside. In the lone-internal-vertex case the
resulting base boundary loses its star of size $k$. A lone port whose
external edge crosses likewise loses its star. If the port's external
edge did not cross, rounding removes $k-1$ internal edges and adds one
external edge. The rounded boundary then has size at most
$T-k+2\le k-1$. In each split case the size is less than $k$, so regular
bipartite degree counting makes the rounded shore balanced. If a base
matching misses the rounded boundary, its lift hits the original cut just
once. When rounding adds the external edge of the lone port, missing
that edge forces the port to be matched internally. Therefore the
projection of every covered matching hits the rounded boundary, which
it crosses at least twice by balance. This gives a nonempty cut at no
greater cost.

Every base matching lifts, so a cheaper lifted cover would give a cheaper
unrestricted base cover. The lower bound therefore lifts, as does the
disjoint cover giving equality. Expanding all $k+1$ left vertices
other than $x$ separates every parallel bundle and yields a simple graph.
Each replacement adds $k-1$ vertices to each part, giving
$k+2+(k+1)(k-1)=k^2+k+1$. Expanding one vertex in a simple graph preserves
simplicity and the preceding bounds, proving the stated order for all
further iterations.

## Exact deficit on the base

Set $D=k+r-1\le 2k-4$. Suppose a coloring of deficit at most $D$
avoids rainbow perfect matchings. Call the edges outside the internal
parallel bundles external, and write $e$ for their deficit. In any order
of exposure a repeat costs one unit. A color absent from the entire
external graph is called fresh.

An external pattern is the external part of a perfect matching. A gadget
is active if both its vertices are matched externally. To complete a
rainbow pattern we need distinct colors outside the pattern, one from
each inactive bundle. We first show that **no external pattern is
rainbow**. This is stronger than ruling out rainbow completions.

### Two nearly exhausted bundles

Suppose two bundles together have at most one fresh color. Their
combined incremental deficit after the external edges is at least
$2(k-2)-1$, leaving $e\le1$. Both cannot be ordinary, since that
would cost at least $2(k-1)-1>D$.

* If $e=0$, activate both. For two specials use $xw_1,z_1u,yw_2,z_2v$.
  For an ordinary aimed at $d$ and a special use $xR,Ld,yw,zd'$,
  where $d'$ is the other target. External colors are all distinct.
  The remaining bundles together add at most one repeat after these
  two and all external edges. Each has at least two copies, so each
  supplies a new color in turn. This gives a rainbow matching.
* If $e=1$, equality in the budget forces two specials with exactly
  one fresh color between them, and all remaining copies introduce
  distinct new colors. Leave a bundle containing the fresh color
  inactive and activate the other one alone. The two choices
  $xw,zu,yv$ and $xw,zv,yu$ (one fixed core copy each) share only
  $xw$. The unique external repeated pair cannot spoil both. Complete
  a rainbow choice with the fresh color and new colors elsewhere.

Thus **every two bundles together have at least two fresh colors**.

### A single exhausted bundle

Suppose at least one rainbow pattern exists. Since it cannot be completed, Hall's theorem gives, for each such pattern, $m$ inactive bundles
with at most $m-1$ colors outside the pattern. For $m\ge3$ this costs
at least $m(k-2)-(m-1)>2k-4$ for $k\ge5$. At $k=4$ only one special
exists, so three bundles already have at least eight copies and cost
at least six. The bound increases with $m$. The preceding argument
excludes $m=2$.

Thus some inactive bundle has every color in the pattern. It must be
the same bundle for every rainbow pattern, since two such bundles would
have no fresh color. Fix one of its colors. Every rainbow pattern uses
it, and the bundle costs at least $k-2$ after the external edges, so
$e\le D-(k-2)\le k-2$.

Factor the base into $k$ perfect matchings. This is possible by repeated
Hall applications, since a positive regular bipartite multigraph satisfies
the neighborhood inequality by counting degrees with multiplicities.
The external patterns partition the external edges. Each nonrainbow one
costs at least one repeat within its own edges. Among the rainbow ones
all but the first repeat the fixed color across patterns. Even if none
is rainbow, this gives $e\ge k-1$, a contradiction.

### Counting the external repeats

Expose the core copies first. Each ordinary port pair costs at least one
repeat, or those two new distinct colors and a complementary core copy
form a rainbow pattern. Next expose the groups $xw,zu,zv$ in succession,
leaving all $yw$ edges to the end. A group adding two or more new colors
must have an old color on $xw$, since otherwise some differently colored
new exit and a complementary core copy give a rainbow pattern.
Both exits then have distinct new colors. To prevent a rainbow pattern
every copy of both core types must have the color of $xw$.

Call such a group cheap. Without cheap groups the deficit is at least
$(k-r)+2r=k+r$. Otherwise write $a$ for the common core color and
$m$ for the number of cheap groups. Their exit colors are all distinct
across these groups and differ from $a$. For any two cheap groups $i,j$,
activate them using $xw_i,yw_j$ and opposite exits. The two ways to
assign the exits use disjoint pairs of exit colors. Unless $yw_j$ has
color $a$, at least one assignment is rainbow. Thus if $m\ge2$, all
$m$ deferred cheap edges repeat $a$. If $m=1$, the core alone already
contributes $k-r-1\ge2$ repeats. Either way we recover the $m$ units
saved by cheap groups. This proves $\tau=k+r$ on the base.

## A one-vertex expansion lemma

For any regular bipartite multigraph of degree $k\ge4$, expansion at
one vertex preserves $\tau$ whenever $\tau\le 2k-3$. More precisely,
writing $F'$ for the expansion of $F$,

$$
\min(\tau(F),2k-3)\le\tau(F')\le\tau(F).
$$

The upper bound uses fresh internal colors. Suppose an avoiding coloring
has deficit less than $\tau(F)$ and at most $2k-4=2n-2$, where $n=k-1$.
Here external means the old edges. Write $e$ for their deficit and $B$
for the incremental internal deficit. There is a rainbow old matching.
Discard all internal copies of external colors and retain one edge of
each other internal color. This deletes $B$ edges. If $B<n$, the residual
square after choosing the external port still has a perfect matching:
the full square has $n$ disjoint cyclic matchings. Thus $B\ge n$ and
$e\le n-2$.

**Square observation.** In a complete $n$ by $n$ block with some colors
forbidden, delete forbidden edges and retain one edge per allowed color.
If this deletes at most $2n-3$ edges and no rainbow allowed matching
exists, an entire star is forbidden. Indeed every keeper choice has
a Hall obstruction requiring a deleted rectangle of dimensions
$a$ by $n-a+1$. For $2\le a\le n-1$ that costs at least $2n-2$.
Hence exactly one vertex is isolated, since two stars use at least
$2n-1$ edges. A change of one keeper cannot change the isolated vertex:
the union of the two deletion sets has size at most $2n-2$. All choices
are connected by single changes. Every allowed edge can be kept, so
the fixed isolated star is entirely forbidden.

Factor $F$ as before. At least $k-e$ factors are rainbow externally.
Each leaves an $n$ by $n$ square in which its external colors are
forbidden. Keeping one edge of each allowed color there deletes at
most $B$ edges, by restricting the global deletions and restoring
representatives as needed.

* If $e>0$, then $B\le2n-3$. Every rainbow factor forces a forbidden
  star of size $n$. All these stars consist of internal edges of external
  colors, numbering at most $B<2n$ in total. All forced stars have the same center,
  since distinct centers require at least $2n-1>B$ edges. Fix any
  internal edge at that center in the full block. It is present in all
  but one factor's square, since its port is used externally just once.
  If $f$ factors are nonrainbow, the edge's color occurs externally
  in at least $k-f-1$ rainbow factors. Counting repeats inside the
  nonrainbow factors and across the rainbow ones yields
  $e\ge f+(k-f-2)=k-2>n-2$.
* If $e=0$ and an internal edge has an external color, that color occurs
  in just one old factor. For every other factor at most $B-1$ deletions
  suffice in its square: that edge either disappears with the omitted
  port or its color can keep one representative. Thus at least two
  factors force forbidden stars. They are edge-disjoint because their
  external palettes are disjoint, contradicting $B<2n$.
* If $e=0$ and no colors are shared, work in the full $n$ by $n+1$
  block. After keeping one edge per color, a failure to saturate the
  $n$ inner vertices requires a deleted rectangle $a$ by $n+2-a$.
  For $2\le a\le n$ this costs at least $2n>B$. A single isolated
  inner vertex cannot persist under every keeper choice: changing one
  representative to touch it cannot isolate another inner vertex,
  since two full rows require $2(n+1)>B+1$ deletions. A saturating
  matching leaves one port free, and the old factor using it completes
  the rainbow matching.

This proves the lemma. Expanding several vertices in sequence produces
the same graph as simultaneous expansion with the same port assignments.
Since $k+r\le2k-3$, every expansion preserves the base value, including
the $t$ subsequent expansions.

## Reproduction and scope

The [coloring audit](../results/cut_gap_coloring_audit.md) describes
separate searches over color partitions and block deletions, including
the boundary case $k=r+3$.

Run `python -B experiments/cut_gap_bounds.py` from the repository root.
The [recorded cases](../results/cut_gap_bounds.txt) check the base graph
only. Parallel-copy choices are interchangeable for the displayed covers
and coloring. The weighted test keeps the copies distinct and scans every
shore up to complementation. These nine runs do not optimize over colorings
or verify the expansion proof. The exact lower bound above depends on
the two hand arguments, not on these finite checks.
