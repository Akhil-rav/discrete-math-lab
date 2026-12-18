# A branching construction with ratios tending to 3/2

See [the two-cover proof](two_covers.md) for the sharp $3/2$ supremum of $\gamma/\tau$ and the resolution of the degree-21 cases.

Working proof for review. Codex developed this argument and checker in
response to Akhil Ravuri's question about a possible 4/3 ceiling. This
is a paper proof, without formal verification or a priority claim.

Use the [cut and coloring conventions](cut_gap_bounds.md). In short,
$\tau$ minimizes edge count minus color count when every perfect matching
repeats a color. Nonempty full shore boundaries cost their sizes minus one
and cover matchings meeting them at least twice. The minimum total cost
is $\gamma$, or $\delta$ if the boundaries must be edge-disjoint.

**Claim.** For integers $r\ge2$, $k\ge3r+3$ and $t\ge0$ there are connected
simple $k$-regular bipartite graphs on $k(k+2r+1)+t(k-1)$ vertices per part
with

$$
(\tau,\gamma,\delta)=(k+r,k+3r,k+3r).
$$

For $k=9,r=2,t=0$ this gives $(11,15,15)$ on 126 vertices per part.
Thus $3\gamma=45>44=4\tau$. Along $k=3r+3$ the ratio is
$(6r+3)/(4r+3)$, tending to $3/2$. This disproves a universal $4/3$
bound. It does not determine the supremum.

## A module with two entries from x

The idea is to let a matching bypass the first repeated pair. Every
bypass must go through a second branch where a different repetition
is forced. A cut surrounding the first pair must still pay for the bypass.

Start with a complete bipartite core with left vertices
$x,y_1,\ldots,y_{k-1}$ and right vertices $v_0,\ldots,v_{k-1}$.
A capital letter denotes a new pair of vertices, one on each side.
An arrow goes from the left vertex of its tail to the right vertex of
its head. An arrow touching a core vertex uses that vertex itself.

For each $0\le i<r$ put $y=y_{i+1}$, $u=v_{2i}$, $v=v_{2i+1}$,
$w=v_{2r+i}$. Remove $xu,xv,yw$ and insert the following nine arrows
using fresh pairs $A,B,C,D$ for this module:

~~~text
x -> A -> u        x -> B -> C -> v
y -> A -> B -> D -> w
~~~

Here the three displayed routes specify the edges, with different
arrows at each step. Each of $A,B$ has two incoming and two outgoing
arrows. Each of $C,D$ has one of each. For $2r\le j<k$ replace
$xv_j$ by $x\to P_j\to v_j$ with a fresh ordinary pair $P_j$.
The column $w$ also occurs as an ordinary target, on a different route.

At each pair with $p$ incoming arrows add $k-p$ internal parallel edges.
All degrees are now $k$. There are $m=4r+k-2r=k+2r$ pairs and $k+m$
vertices on each side. As undirected paths we can route every original
core edge separately: whenever a route passes through a pair use a
distinct internal copy to join its two vertices. There are enough copies
since $k-p\ge p$. These edge-disjoint paths include every vertex, and
the base is connected.

## Two upper certificates

In a perfect matching each pair either uses one internal copy or uses
one incoming and one outgoing arrow. The arrow selected at $x$ therefore
continues to a core target. In a branching module the possible paths
are $xAu,xABCv,xABDw,xBCv,xBDw$.
Give one color each to the following pairs of arrows, using separate
colors in separate modules:

$$
\{xA,Au\},\qquad \{BC,Cv\},\qquad \{BD,Dw\}.
$$

Color the two ordinary arrows alike for each ordinary pair. All other
edges receive fresh colors. Every listed path repeats a color, even
if another path starts at $y$ in the same matching. The deficit is
$3r+(k-2r)=k+r$.

Use the boundaries of $A,C,D$ in every module and of every ordinary
pair. They are disjoint because no arrow joins two chosen pairs.
Each path visits a chosen pair, forcing two hits. Total cost is
$T=5r+(k-2r)=k+3r\le2k-3$.

## A matching certificate for all boundaries

Take one witness per path in the following table. Use the path arrows,
one internal copy at every pair off the path, and a direct matching of
the remaining core. That square is complete minus a partial matching:
the only missing edges away from $x$ are the distinct $yw$ edges.
Extending their restriction to a permutation and shifting it cyclically
gives the required completion.

| Path | Weight |
|---|---:|
| $xAu$ | 3 |
| $xBCv$ | 1 |
| $xBDw$ | 1 |
| $xP_jv_j$ | 1 |

The total is $T$. We show that each nonempty boundary has size **strictly
greater** than the weight of witnesses it covers. This is automatic above
size $T$. If the smaller side among the core vertices has $a$ left and
$b$ right, $2\le a+b\le k$, the original core routes require at least
$k(a+b)-2ab\ge k(a+b)-(a+b)^2/2\ge2k-2$ crossings. Thus orient the shore
to contain at most one core vertex.

**No core vertex.** Call a pair full if both vertices are inside, split
if exactly one is inside. In the absence of splits write $a,b,c,d$
for the indicators of full $A,B,C,D$. The module's boundary size and
covered weight are

$$
F=4a+4b+2c+2d-2ab-2bc-2bd,\quad
W=3a+(b\lor c)+(b\lor d).
$$

Indeed the three internal links between pairs are $AB,BC,BD$, and a
witness crosses twice or more precisely when its path visits a full
pair. Therefore

$$
F-W=a+2b-2ab+(1-b)(c+d)
$$

is positive for every nonempty selection. A full ordinary pair costs
two crossings for weight one.

For any nonempty selection of pair vertices, with $s$ splits and $f$
full pairs, sum the contributions of the separate pairs, then subtract
two per selected link between pairs. The link graph is a forest, so
the size is at least $ks+2f-2(s+f-1)=(k-2)s+2$. Two splits are
impossible within budget. With one split, its module (or ordinary
pair) supplies at least $k$ crossings by the same forest count, against
weight at most five. Every witness from a different module or ordinary pair gains a
single hit from the split. Its own path had an even hit count because both ends are outside,
so coverage does not change. This proves the strict bound.

**One core vertex.** Start from the singleton boundary of size $k$.
For each module the increment is its no-core boundary size minus twice
the number of selected incident arrows to that vertex. First exclude splits.
With two splits at least $2k-4$ internal
copies cross and at least $k-4$ of the singleton's $k$ crossing routes
avoid both split pairs, exceeding $T$. Three or more splits cost
$3(k-2)>T$ internally.

With one split, at most one of the singleton's routes uses the split
pair, since the two original routes through $A$ or $B$ have distinct
ends on both sides. At least $k-1$ crossing routes are unaffected.
A one-input split contributes $k-1$ internal edges. A two-input split
contributes $k-2$, and either all $k$ singleton routes avoid the pair
or the other route through the pair has both ends outside. In the
latter case that other route must cross once more besides its split
internal edge. This crossing is distinct from all the unaffected
routes' crossings. In every case the size is at least $2k-2$.

For unsplit modules, a covered witness must visit a full pair, or its
only hit is at the lone core vertex. Thus its module's charge is at
most $W$. A nonempty module adds at least $F-4$, so its increment
minus charge is at least $-3$. For an ordinary full pair incident
to the singleton, the witness hits only once and the increment is
zero. Otherwise its increment of two pays for weight one. Altogether
size minus covered weight is at least $k-3r\ge3$.

Summing the certificate over a cut cover counts every witness at least
once, even with duplicate or overlapping boundaries. This proves both
cut lower bounds.

## Why fewer repeats cannot suffice

Suppose the deficit is at most $D_0=k+r-1\le2k-7$ in an avoiding
coloring. Call all edges except internal parallel copies external.
No perfect matching has a rainbow external part. Indeed, if one did,
Hall's theorem on unused colors would give $q$ inactive bundles with
at most $q-1$ colors outside that part. After exposing the external
edges they cost at least $q(k-2)-(q-1)$ repeats, too many for $q\ge2$.
Thus a single bundle has all its colors on that external part. This
must be the same bundle for every such rainbow part, as two would
cost $2(k-2)>D_0$. In a factorization into $k$ perfect matchings
(obtained by repeated Hall applications), each nonrainbow external
part costs one repeat and all rainbow parts contain a fixed color of
that bundle. Thus the external deficit is at least $k-1$. The bundle
alone adds at least $k-2$, a contradiction.

Now consider one witness path of length two or three in the table.
If its arrows have distinct colors, no remaining direct core square
can be completed using distinct colors avoiding them. In that square
of side $n=k-1$, delete forbidden colors and retain one representative
per remaining color. At most $D_0\le2n-5$ present edges are deleted,
by exposing the path first. The missing core edges form a partial
matching. A Hall rectangle with dimensions $a,n+1-a$ and smaller
dimension $b\ge2$ requires at least $b(n-b)\ge2(n-2)$ present deletions.
Hence each representative choice isolates a vertex. Two stars together
have at least $2n-3$ present edges, so the isolated vertex cannot change
in one representative swap (union of deletions at most $2n-4$). All
choices are joined by swaps, hence every edge of the fixed star has
a forbidden color.

One rainbow path therefore forces at least $n-1-3=k-5$ repeats among
the direct core edges. Moreover after exposing the whole direct core,
each of the $k$ edge-disjoint primary paths (omit $xBDw$ in each module)
costs at least one repeat. Otherwise its colors are distinct and absent
from the core, contradicting the star conclusion. This gives at least
$2k-5>D_0$ repeats if even one witness path is rainbow.

Thus all witness paths repeat. Each module costs at least three repeats:
expose $xAu$, then $xBCv$, then the two additional arrows of $xBDw$.
The last repetition must involve one of these two new arrows since only
$xB$ is shared. Ordinary paths cost one each. This contradicts $D_0$.

## Expansion and checks

Expand the left vertex of each of the $m$ pairs using the complete port
block of [the expansion lemmas](cut_gap_bounds.md). This separates all
parallel copies and preserves connectivity, degree and bipartition.
The old coloring and disjoint upper cover lift, the cut rounding applies
since $T\le2k-3$, and the one-vertex deficit lemma applies since
$k+r\le2k-3$. The order per side becomes $k+m+m(k-1)=k(k+2r+1)$.
Each subsequent expansion at an arbitrary vertex preserves these
properties and adds $k-1$ per side.

Run `python -B experiments/branching_gap.py` for the [recorded cases](../results/branching_gap.txt).
Columns give degree, module count, displayed deficit, cut cost, simple
side size before iteration, assignments represented by the recurrence,
all nonempty shore representatives up to complement, and minimum slack.
The checker constructs distinct edge copies, routes, full matching
witnesses, and the displayed certificates. After the core-size pruning,
it enumerates all local vertex assignments with at most two splits in
total. At fixed total split count a witness gains one hit per split
outside its own module. The recurrence adds each module's change to
the singleton or empty core baseline and subtracts its covered weight,
minimizing at each split count and nonempty flag. Counts record all
represented assignments, not just minimizers. Larger split totals are
pruned by internal edges. These checks do not optimize over colorings
or test expanded graphs.
At degree nine a second scan directly forms the 14,319,615 remaining
boundaries after core and split pruning, testing the full witness masks
on those within budget without the local recurrence.
