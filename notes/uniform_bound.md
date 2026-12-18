# A uniform bound via singleton matchings and directed paths

See [the two-cover proof](two_covers.md) for the sharp $3/2$ supremum of $\gamma/\tau$ and the resolution of the degree-21 cases.

Working proof developed by Codex for review. Use [the parameter definitions](cut_gap_bounds.md).
The host is a finite loopless $k$-regular bipartite multigraph, $k\ge1$,
with $n\ge2$ vertices per part. No connectivity or simplicity assumption
is needed. We allow overlaps in the resulting cover.

**Claim.** If $D=\tau$ and $s=D-k$, then

$$
\gamma\le\min(2k-1,k+4s),\qquad \gamma/\tau<8/5.
$$

The two-vertex bound uses a shore of two left vertices. Every regular
bipartite graph factors into perfect matchings by repeated applications
of Hall (count incident edges), so an avoiding coloring needs at least
$k$ repeats. At $s\ge k/4$ the ratio follows from the two-vertex bound.
At $s<k/4$ use $(k+4s)/(k+s)<8/5$.

The idea is to contract a nearly perfect matching whose colors occur
nowhere else. Any perfect matching must then follow a directed path
between the two free vertices. We pay for cuts around sets that every
such path must visit. A final counting refinement rules out ratios
above $3/2$ through degree 17. The [switching argument](representative_switches.md) extends this to degree 20.

## A matching using only singleton colors

Fix an avoiding coloring of deficit $D$. For $4s\ge k-1$ the claimed
cost bound already follows. In fact we show that if $k\ge3$ and $2s\le k-2$ the
edges of globally singleton colors contain a matching of size $n-1$.

Let $b$ be the sum of class sizes minus two over nonsingleton classes
(that is, sum the excess separately for each class). The number of
nonsingleton edges is $N=2D-b<3k$. If the maximum singleton matching
has deficiency at least two, its deficiency is exactly two: a deficient
left set of deficiency $d$ needs at least $kd$ nonsingleton edges to the
complement of its singleton neighborhood. Such a set of maximum
deficiency exists by Hall, or by adding universal dummy right vertices
until the left part can be saturated.

Fix a maximum singleton matching. In the singleton graph orient unmatched
edges left to right and matching edges right to left. Let $P$ be the
vertices reachable from the two free left vertices, $Q$ those that
can reach the two free right vertices. The sets are disjoint by absence
of an augmenting path. Each is made of whole matched pairs and its two
free vertices. All left exits of $P$ and right exits of $Q$ are
nonsingleton: unmatched singleton edges would give further reachability.
Each exit set has size at least $2k$ by degree counting. At least
$4k-N$ edges therefore run from left vertices of $P$ to right vertices
of $Q$. Call these links.

Every left vertex in $P$ can be left free by flipping an alternating
path inside $P$. Call a pair of such vertices compatible if a singleton
matching inside $P$ leaves exactly those two free. Incompatibility,
including equality, is an equivalence relation. Indeed, if $a,c$ can
be free together and $b$ differs from them, compare that matching to
one leaving $b$ free. In their symmetric difference the path starting
at $b$ ends at $a$ or $c$ since all right vertices are saturated.
Flipping it leaves $b$ free with the other one. The same partition
exists on the right in $Q$. Two links differing in both endpoint
classes must have the same color: use the two internal singleton
matchings and the fixed singleton matching outside $P\cup Q$ to
complete them to a perfect matching.

In a factorization at least $3k-N=k-2s+b\ge b+2$ factors have exactly
two nonsingleton edges, since each needs at least two. Both are links
by the two exit counts for matchings. Their endpoints are compatible
on both sides: two forward hits leave no reverse hits at either shore,
so the remaining matching edges inside each shore are singleton.
These factors cannot all use the same repeated color, since a class
of size at least $2(b+2)$ would contribute more than $b$ to the excess.

Take two such factors of different colors. Label the endpoint classes
of the first pair $(1,1),(2,2)$. Both links of the second must agree
with each of these in some coordinate. Thus they occupy $(1,2),(2,1)$.
No third color can occur on any link: neither off-diagonal position
agrees in a coordinate with both off-diagonal positions. This gives
at most $4+b$ links, whereas $4k-N=2k-2s+b\ge k+2+b$. This is a
contradiction for $k\ge3$. For $k=2$ the only relevant case is $s=0$,
already giving partnered pairs as in [the earlier proof](cut_gap_upper_bounds.md).
For example, coloring each of the two perfect matchings of $K_{2,2}$
with its own color leaves no singleton edges, so the restriction matters.

## The directed graph

Assume now $k\ge3$ and $2s\le k-2$. Contract a singleton matching of
size $n-1$ into nodes, discard its matched edges, and orient all
other edges from left to right, retaining parallel copies. Loops
may be discarded. The free left vertex is a source $x$ of outdegree
$k$ and the free right vertex a sink $y$ of indegree $k$. Other nodes
have equal indegree and outdegree. No rainbow directed path goes from
$x$ to $y$, since it would augment the matching, with all unchanged
matching edges globally unique. Conversely every perfect matching
contains a directed source-to-sink path: at every contracted node
it either matches internally or enters and leaves once. A set of
internal nodes corresponds to a balanced shore. A path visiting it
forces at least two matching hits on its boundary.

Let $R$ consist of vertices reachable by a rainbow path from $x$,
including $x$. It excludes $y$. Let $q$ be the number of arcs leaving
$R$, so $q-k$ enter it. Each exiting arc has a color present inside
$R$: otherwise a rainbow path to its tail could be extended.
Keep one arc of each internal color in $R$, deleting $h$ other internal
arcs. Exposing these internal arcs first, then the exits, shows
$h+q\le D$. Denote the retained graph by $H$.

Let $U$ be the nodes in $R$ unreachable in $H$. Here reachability is always from $x$. Each exit with tail
outside $U$ has a representative arc of its color traversed by **every**
path in $H$ from $x$ to that tail. Otherwise such a path, automatically
rainbow, extends across the exit.

For each such representative take the nonempty set of reachable nodes
that require its traversal. These sets are nested or disjoint. If
two arcs are both required for one node, order them on a simple path
to it. Every path to the tail of the later arc must traverse the earlier
arc, for otherwise concatenation with the suffix gives a walk avoiding
the earlier one. Thus requiring the later arc implies requiring the
earlier one. Keep only distinct maximal sets, say $t\le q$ sets.
Each has at most one incoming retained arc from reachable nodes
outside it: any different arc could be appended to a path avoiding
the required arc. No set contains $x$.

## Paying for the cuts

Take these $t$ sets and also $U$ if nonempty. Every exit tail belongs
to one of them, so their boundaries cover every perfect matching.
Every incoming arc from $U$ to a maximal set is an outgoing arc of
$U$. In the full directed graph $U$ has at most $h+q-k\le s$ incoming
arcs, since there is no retained one from reachable vertices.
Its outdegree across the boundary is the same.

Merge $U$ with every maximal set receiving an arc from it, leaving
the other sets unchanged. At most $s$ sets are merged into $U$.
The resulting groups still cover, since every source-to-sink path
visits their union and both ends are outside. There are at least $t-s$
nonempty groups. Counting incoming arcs across the groups costs at
most $t+h+q-k\le t+s$: there is at most one retained incoming arc
from reachable nodes per original maximal set, none from $U$ across
groups, and deleted arcs and entries from outside $R$ are charged once
at most by their heads. Each group is balanced, so its cut size is twice
its incoming count. Discard groups of zero boundary if necessary:
in fact each maximal set contains a reachable node, and $U$ alone
when nonempty is reachable in the original graph by definition of $R$.

Hence the total cost is at most

$$
2(t+s)-(t-s)=t+3s\le q+3s\le k+4s.
$$

## How close is this to 3/2?

Let $m$ count maximal sets receiving an arc from $U$. When $U$ is
nonempty, the exact number of groups is $t+1-m$, giving

$$
\gamma\le t+2s+m-1\le k+3s+(m-1-h)\le k+4s-2.
$$

Indeed $t\le q\le k+s-h$, $m\le s$ and $h\ge1$ because every node
of $R$ has a path in the original induced graph. When $U$ is empty
we have $\gamma\le t+2s\le k+3s$.

### Excluding equality in the last estimate

For $s\ge3$ and $2s\le k-2$ we can always achieve $k+4s-3$.
Otherwise **every** choice of representatives must attain the last
bound, hence $h=1$, $m=s$, $t=q=k+s-1$, and $U$ is nonempty.
There is one duplicated internal color with two possible representatives
$e,e'$. Call the two graphs $H,H'$ and use primes for the second choice.
As $t=q$ each exit has a distinct maximal required set with its own
representative, and every exit tail is reachable. The same holds in $H'$.

Shrink each required set in $H$ to nodes having a path inside that
set to its associated exit tail, including the tail itself. This keeps
the incoming bound: a retained arc into the shrunken set from a removed
node of the same set would give that node such a path. Thus the counting
argument still applies and $s$ different shrunken sets must receive arcs
from $U$. Since $U$ has at most $s$ incoming arcs in the original
graph, all $s$ outgoing contacts are distinct and there are no others.
No contact is $e'$: to have any unreachable node in $H$, a path in
the original induced graph from $x$ must enter $U$ via the sole missing arc
$e'$. Each contact therefore belongs to $H$.

Every node in $U$ is reachable in $H'$: choose a rainbow path
from $x$ to that node inside $R$. It must enter $U$ via $e'$ and
cannot also use $e$. Its suffix from the head of $e'$ stays inside
$U$ since there is no other entry from the reachable part of $H$.

For each contacted set take its contact followed by an internal path
to its exit tail. These $s$ suffixes are edge-disjoint because the
sets are disjoint and contacts enter from $U$. Thus at most one suffix
uses $e$, including the possibility that $e$ itself is the contact.
Each other suffix survives in $H'$. Such a suffix does not use that
exit's representative in $H'$: an unchanged representative enters
its required set from outside (take a simple path to its head), and
a changed one is $e'$, which enters $U$. Every path in $H'$ to the
contact's starting node must therefore use that exit's representative,
or concatenation would give a walk avoiding it. Moreover the head of
$e'$ can reach the starting node inside $U$ by the rainbow-path suffix
above. That segment cannot use the representative either: $e'$ enters
from outside and an unchanged representative has reachable tail in
$H$, outside $U$. Hence the head of $e'$ lies in each of at least
$s-1\ge2$ distinct maximal required sets in $H'$, contradicting
disjointness.

### What remains

When $3s\ge k-2$ the two-vertex bound already gives ratio at most
$3/2$. Otherwise the singleton lemma applies for $k\ge3$. For $s\le2$
the first estimate gives $\gamma\le k+3s$ whether or not $U$ is empty.
For $s\ge3$ the sharper estimate above implies that any counterexample
to a $3/2$ ceiling must have

$$
s\ge5,\qquad 3s+2<k<5s-6.
$$

Before applying the [switching argument](representative_switches.md), the first possible parameters by these inequalities are $s=5,k=18$,
where exceeding $3/2$ requires $D=23$ and $\gamma=35$.
For every choice of the singleton matching and representatives it
would require $m\ge h+2$. Establishing $m\le h+1$ for some choice
would suffice for the desired ceiling, but is not proved here.

The cost argument adds boundaries without requiring disjointness.
It does not give an analogous bound for $\delta$. Together with the
[branching examples](branching_gap.md) it places the unrestricted
supremum between $3/2$ and $8/5$, inclusive. It rules out convergence
to two, but does not determine the supremum.

## Finite checks and provenance

Run `python -B experiments/check_uniform.py` to reproduce the
[small network checks](../results/check_uniform.txt). The five directed
networks are specified by their path lists in the script. Each row gives
the network name, edge partitions, partitions avoiding rainbow paths,
representative selections, selections with unreachable vertices, and
selections requiring a merge. These are tests of the directed separator
calculation only. They use all partitions regardless of optimality and
do not check the singleton lemma or the infinite statement.

An isolated Codex reviewer examined the singleton argument and the
$k+4s$ bound. The degree-two exception is handled separately above.
A second pass on the sharpened count prompted the explicit check
that a switched edge might itself be a contact. No formal verification, external review or priority claim.
