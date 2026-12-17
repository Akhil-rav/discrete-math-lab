# Changing representatives in the directed separator

See [the two-cover proof](two_covers.md) for the sharp $3/2$ supremum of $\gamma/\tau$ and the resolution of the degree-21 cases.

Codex working proof for review. Throughout, use the hypotheses and notation
of [the singleton matching and separator proof](uniform_bound.md). In
particular $k\ge3$, $s=\tau-k$, $2s\le k-2$. The bounds concern $\gamma$,
with overlaps allowed.

**Result.** If at most one internal arc needs deleting ($h\le1$), then
$\gamma\le k+3s$. In general, for $s\ge5$,

$$
\gamma\le k+4s-\max\{4,\lceil\sqrt{2s+4}-1\rceil\}.
$$

Together with the two-vertex bound this rules out $\gamma/\tau>3/2$
through degree 20. The correction grows with $s$, but does not improve
the asymptotic constant $8/5$.

## Keeping track of exits

Fix the singleton matching, rainbow-reachable set $R$ and its $q$ exits.
For each representative selection $H$, write $U$ for the unreachable
vertices in $R$ and $t$ for the number of maximal required sets.
Trim each maximal set to the vertices that can reach an exit tail
inside that set by retained arcs staying in it. Allow length zero.
This keeps every exit tail in the set and cannot introduce a retained
entry from a removed vertex of the same set, by backward reachability.
Call the trimmed sets groups, before merging any into $U$.

Put $a=q-t$, and let $m$ count groups receiving an arc from $U$.
Each group contains at least one exit tail. Counting exits with
multiplicity, $a$ pays for every exit from $U$ and all but one exit
in each group. In particular at most $a$ groups have multiple exits.
If $U$ is empty the previous proof gives $\gamma\le k+3s$.
Otherwise the same incoming-arc count gives

$$
\gamma\le t+2s+m-1\le k+3s+m-1-h-a,\qquad m\le s. \tag{1}
$$

## Charging a contact to an arc

Call an arc internal to $R$ variable if its color occurs at least twice
inside $R$. There are at most $2h$ variable arcs, since a class of
size $p\ge2$ costs $p-1$ deletions. All other internal arcs are fixed.

For every contacted group with exactly one exit $i$, take a rainbow path
to the start of a contact from $U$, the contact itself, then a retained
path inside the group to the tail of $i$. This walk need not be rainbow.
Charge $i$ to its **last variable arc** $d$. Such an arc exists, since
the first path reaches $U$. The segment after $d$ is fixed.

**Key observation.** In *any* selection reaching the head of $d$, all
exits charged to $d$ belong to one group of that selection.

Indeed, the fixed segment avoids the color of $i$. If this color has
several internal copies this is automatic. Otherwise its unique arc
is the original group's required arc, since the tail of any generating exit survives trimming and the group has just one
exit. That arc enters the original maximal set from outside: on a simple
retained path to the exit tail its tail is reachable without the arc,
and its head requires the arc (otherwise append the remaining path).
It cannot occur inside the group or on the contact, whose tail is in
$U$. If the fixed segment starts before the contact, the part up to
the contact stays in $U$, since a retained path from a reachable node
cannot end in $U$. This proves the assertion about the color.

Now every retained path to the head of $d$ in the new selection must
use the new representative of the exit color. Otherwise append the fixed
segment and erase cycles to reach the exit tail without that representative.
The same reasoning applies at each vertex along the segment. Thus the
head and the exit tail lie together in a maximal required set, and
trimming keeps the head too. Disjointness proves the observation.
A selection reaching the head always exists by retaining a rainbow
path to it, since it lies in $R$.

## One deletion

If $h=0$ there is no unreachable vertex. If $h=1$, call the two
possible arcs $e,e'$ and the selections retaining them $H,H'$.
Use primes for counts in the second selection. Suppose both violate
$m\le a+2$, as otherwise (1) suffices.

Let $b$ count single-exit contacts (one per group) charged to $e'$ in
$H$, and $b'$ those charged to $e$ in $H'$. Every rainbow path in $R$
to $U$ uses $e'$ and avoids $e$, so the head of $e'$ is reachable
in $H'$. The reverse holds as well. In $H$ at most one single-exit
group can charge to $e$: its head must then be reachable (the arc
is retained and ends in that group, since the initial rainbow path
cannot use it), so the observation applies. Hence
$b\ge m-a-1\ge2$, and likewise $b'\ge2$.

In $H$ the head of $e$ therefore lies in a group with at least $b'$
exits. No single-exit group there can charge to $e$. The number of
multiple-exit groups is at most $1+a-(b'-1)$, counting this group
first. Consequently

$$
a+3\le m\le b+1+a-(b'-1),
$$

so $b\ge b'+1$. Interchanging the selections gives a contradiction.

## Several deletions

Choose $H$ maximizing $a$ over all selections. Each variable arc can
receive at most $a+1$ charges, by applying the observation in a selection
reaching its head. Thus $m\le a+2h(a+1)$. If $\gamma>k+3s$, then
$h\ge2$ and (1) gives, with $p=h+a$ and $J=k+4s-\gamma$,

$$
J\ge p+1,\qquad J\ge s+1-2ha-h.
$$

If $J\le3$, then $h=2,a=0$, giving $J\ge s-1$, impossible for $s\ge5$.
Also $s\le J-1+2ha+h\le2(J-1)+(J-1)^2/2$ by $2ha\le p^2/2$.
Solving gives the stated bound. If $\gamma\le k+3s$, it follows directly
since the claimed correction is at most $s$ for $s\ge5$.

For a ratio above $3/2$ we need $k>3s+2$ from $\gamma\le2k-1$.
This puts us in the singleton range. The earlier bound excludes $s\le4$.
For $s\ge5$ we now need $k<5s-8$, so $s\ge6$ and $k\ge21$.
At degree 21 the only numerical possibility left by this estimate is
$(\tau,\gamma)=(27,41)$. No existence claim is intended.

## Checks

Run `python -B experiments/check_switches.py` and compare with
[the output](../results/check_switches.txt). The first seven networks
use all color partitions. The last uses just one specified coloring,
with the extra two-cycle listed after the paths. It exercises two exits
charged to the same arc. Columns after the name count partitions,
avoiding partitions, selections, selections with unreachable vertices,
selections with contacts, avoiding partitions with one deletion,
single-exit charges, and the largest bundle of charges in one selection.
The tests concern the directed counting argument only. A separate Codex proof review found no gap in the switching argument. These are hand
arguments with finite checks, without Lean verification or a priority claim.
