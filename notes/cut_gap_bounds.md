# How much can a cut restriction cost for rainbow perfect matchings?

A color class can force a collision in a perfect matching by containing
two of its edges. What changes if we insist that each such class be the
boundary of a vertex set? The construction below uses triples of edges
where a natural boundary needs four. A second, cheaper cover limits how
often this saving can accumulate.

**Working result for review.** Codex developed the arguments and generated
the finite checker with Akhil Ravuri's research direction. The proofs below
are hand arguments awaiting independent review. No priority claim is made.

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
\tau\le k+r,\qquad \gamma=\delta=k+r+s.
$$

**Exact regime.** If $k\ge 2r+3$ and $k(k-1)>\binom{k+r}{2}$, then
$\tau=k+r$ and the gap is exactly $s$. In particular $k\ge3r+2$ gives
an exact gap of $r$. At degree eight the example on 73 vertices per side
has parameters $(10,12,12)$. The last two sections prove the coloring
lower bound separately.

For fixed $k\ge5$ the largest guaranteed saving $s$ from these displayed
certificates is $\lfloor(k-2)/3\rfloor$. Indeed $s\le r$ and
$2s+2\le k-r$, with the bound attained by choosing $r=\lfloor(k-2)/3\rfloor$.
This optimizes the certificate within this construction only. Along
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

## Why a cheaper coloring cannot work on the base when $k\ge 2r+3$

Suppose an avoiding coloring has deficit at most $D=k+r-1$. Call all
edges except internal gadget copies external. Let $e$ be the deficit
restricted to external edges. When edges are added in any order, the
increment in deficit counts how many have a color already seen.

Consider triples activating just one gadget. For an ordinary gadget
take its ports and any copy of the complementary core edge. For a
special one take $xw,zu,yv$ or $xw,zv,yu$, again with any core copy.
Each triple needs just one internal edge in every other gadget.

**No such triple can be rainbow.** Otherwise Hall's theorem on unused
colors gives a set of $m\ge1$ other bundles offering at most $m-1$
different colors outside the triple. Adding those bundles after all
external edges costs at least $m(k-2)-(m-1)$ in deficit. For $m\ge2$
this exceeds $D$ since $k>r+4$ when $r\ge2$. At $r=1$ there is only one
special bundle, so the bound improves by at least one for $m\ge2$,
also excluding $k=5$.

Thus one bundle has its entire palette in the triple. All rainbow triples
must obstruct on the same bundle, since two such bundles would add at
least $2(k-2)>D$ after the external edges. Consequently $e\le r+1$,
and every rainbow triple contains one fixed color from that bundle.
Use the $k-r$ edge-disjoint ordinary triples allocated in the weighted
proof. Each nonrainbow triple costs at least one repeat internally,
and among the rainbow triples all but the first repeat the fixed color.
Hence $e\ge k-r-1>r+1$, a contradiction.

Now expose the core copies first. Each ordinary port pair adds at least
one repeat, since two fresh distinct colors would give a rainbow triple.
Each special group $xw,zu,zv$ adds at least two repeats unless **all**
core copies have one common color. Indeed, if two new distinct colors
occur and $xw$ has a new color, a differently colored new exit gives a
rainbow triple. Otherwise both exits have new distinct colors, forcing
every complementary core copy to match $xw$. In that exceptional core
case each special group still costs at least one, and the core already
costs $k-r-1\ge r$. In both cases the deficit is at least $k+r$.

## Why expansion preserves this coloring lower bound

Suppose the old graph has $\tau\ge k+r$, under both exact-regime hypotheses, and expand
one or more vertices as above. Assume an avoiding coloring with deficit
at most $D=k+r-1$. Here external means all old edges, including edges
between blocks. Write $e$ for their deficit and $B$ for the additional
deficit from all new edges. Put $n=k-1$.

There is a rainbow external perfect matching on the old graph. If
$B<n$, discard all internal edges of external colors and keep just one
internal copy of each other color globally. This removes $B$ edges.
Each residual complete block before deletions has $n$ edge-disjoint
perfect matchings (cyclic shifts), so every block can still be
completed, a contradiction. Thus $e\le D-n=r$.

Factor the old graph into $k$ perfect matchings, repeatedly applying
Hall's theorem (regularity gives the neighborhood inequality by counting
edges). Let $f$ factors be nonrainbow. Then $f\le e$, by counting
repeats within disjoint factors. For each rainbow factor independently
complete each block by a uniform random bijection on the remaining
$n$ ports and $n$ inner vertices.

For a color with $a$ external and $b$ internal edges, put
$l=b$ if $a>0$, and $l=b-1$ otherwise. Thus $\sum l=B$.
Sum expected equal-color pairs over all rainbow factors.

* Two internal edges in distinct blocks contribute at most
  $(k-2)/n^2$ if their ports are unavailable in different factors,
  and at most $(k-1)/n^2=1/n$ even if those factors coincide.
  In one block incident edges cannot co-occur. Two independent edges
  have two distinct unavailable factors and contribute at most
  $(k-2)/(n(n-1))=1/n$.
* For $a>0$ let $p$ be the number of rainbow factors containing this
  color. Each such factor contributes at most $b/n$ external-internal
  pairs in expectation. Moreover $p\le1+e-f$. Indeed the sum, over
  external colors, of the number of factors using each color minus one
  per color equals $e$ minus the total within-factor repeats, at most
  $e-f$.

Thus after multiplying by $n$, each color costs at most
$\binom{l+1}{2}+(e-f)l$ in expected pairs, including when $a=0$.
If every completion fails, each rainbow factor contributes at least
one pair. Summing, using $B\le D-e$, gives

$$
n(k-f)\le \binom{B+1}{2}+(e-f)B\le \binom{D-f+1}{2}.
$$

But the left side minus the last expression increases weakly as $f$
runs from zero to $r$, with successive difference $D-f-n=r-f$.
At zero the difference is $k(k-1)-\binom{k+r}{2}$, increasing in $k$
for $k\ge 2r+3$ and equal to $r^2+3r+1$ at $k=3r+2$. It is positive by hypothesis. This contradiction
proves the lower bound through every expansion. For instance, the criterion also applies at
$(k,r)=(7,2)$, where the second cover is cheaper and the triple is
$(9,10,10)$.

## Reproduction and scope

Run `python -B experiments/cut_gap_bounds.py` from the repository root.
The [recorded cases](../results/cut_gap_bounds.txt) check the base graph
only. Parallel-copy choices are interchangeable for the displayed covers
and coloring. The weighted test keeps the copies distinct and scans every
shore up to complementation. These tests do not optimize over colorings
or verify the expansion proof. The exact lower bound above depends on
the two hand arguments, not on these finite checks.
