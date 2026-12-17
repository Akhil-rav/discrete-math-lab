# Summary

**No mathematical gap found** in Theorems 1 and 5 or Lemmas 2, 3, 4, 6 and 7.
The proof gives $2\delta\le3\tau-1$ and examples approaching the ratio
$3/2$ already for $\gamma$. This is a sharp supremum, not an attained maximum.

Reviewed 17 December 2026. [LaTeX source](../papers/sharp_cut_cover_ratio.tex),
revision 9ec888a, Git blob 0aec3996042b55c967260677893d0f0101e48eed.
All 463 source lines were in scope, including definitions, closing material
and the bibliography. The source is self-contained. Its lexical inventory
does not expand TeX packages. The review used the actual definitions and
proofs, not a PDF extraction or the earlier review. It did not recheck typesetting.

A fresh isolated Codex pass checked correctness and adversarial cases.
The coordinating pass independently reconstructed the proof, checked notation,
exposition, headline scope and the citation, then reconciled the results.
Two further searches used other terminology and citation chains.
These were internal reviews with default settings, without external referees
or independently confirmed model settings. The [literature comparison](../notes/literature/sharp_cut_cover_ratio.md)
records the primary texts, inaccessible leads and limitations.

# Main mathematical concerns

None identified. Here are the decisive checks.

**Theorem 1, lines 28–71 and 233–260.** Contracting color classes by
identifications works even with overlap. A class of size $p$ occupying $j$
factors contributes $p-j$ within-factor losses and $p-1$ globally. Thus
the count of at least $k$ repeats is legitimate. A two-left-vertex cut
has size $2k$ and exactly two hits. It also handles $k=1$ and $3s=k-1$.
For $k=2$, a nondigon component supplies two edge-disjoint two-edge
boundaries. With only digons, if both deletions empty one digon, swapping
one representative restores it without emptying another. This works
even if the deleted edges have the same color. In the remaining range
$3s<k-1$ implies $2s\le k-2$.

**Lemma 2, lines 73–117.** If the singleton matching deficiency is $d$,
adding $d-1$ universal right vertices still cannot saturate the left.
Hence $kd\le N<3k$. In deficiency two the alternating regions contain
whole matched pairs with opposite excesses of two. They cannot intersect
because that would augment. At least $4k-N$ nonsingle edges are links.
Exposing a third vertex by a matching exchange leaves it compatible with
one member of any compatible pair. This is precisely the contrapositive of
transitivity of incompatibility. Links differing in both class coordinates
can be extended together using single edges.

If $z$ factors contain exactly two nonsingle edges, $N\ge2z+3(k-z)$,
so $z\ge3k-N\ge b+2$. Each such factor needs both edges at each of the
two deficient shores. No reverse hit is possible and both are links.
One color cannot pay for these pairs since $2z-2>b$. Two colors force
the diagonal and antidiagonal positions in the class grid. No position
meets all four in a coordinate. The upper count $4+b$ contradicts
$4k-N\ge k+2+b$ for $k\ge3$. This argument also handles parallel copies
and disconnected hosts.

**Lemma 3 and the first cover, lines 119–185.** A discarded loop merely
matches a contracted pair internally. The source path in a matching
cannot revisit a node with its unique selected incoming arc. Every
selected region consists of whole pairs, excludes both endpoints and
has a positive boundary. Two adjacent regions lose $2j$ boundary edges
and one cost discount when merged across $j$ links. Preserving their
union suffices because a path visits that union and both endpoints are
outside. This would not justify merging arbitrary covers.

Every exit uses an internal color, giving $q+h\le k+s$. Required sets
are nested or disjoint by ordering the required arcs on one path. A
bypass of the earlier arc to the later tail would bypass it to the final
node. Backward trimming preserves the generating exit tail and cannot
create a retained entry from a trimmed-off vertex. With no unreachable
nodes the cost is at most $t+2(h+q-k)\le k+3s$. Otherwise the $t-m+1$
sets have total incoming count at most $t+h+q-k$. This yields (1).

**Lemma 4 and the second cover, lines 187–260.** A single-exit group's
fixed entry must represent its exit since the generating tail and the
whole final segment requiring the representative survive trimming.
For the last variable arc of the contact walk, the fixed segment before
the contact, if present, cannot leave the unreachable set and then
return on retained arcs. The whole fixed suffix avoids the charged
entry. A repeated color after concatenation with a rainbow prefix must
repeat the *same arc*, since fixed colors occur just once inside $R$.
Cycle erasure therefore preserves avoidance of the entry and leaves a
rainbow path. Its extension by the exit is impossible.

The charged arc starts outside $P$ and ends in $M$, so it cannot also
be a counted variable entry. If charged twice, a fixed prefix in $P$
to the later entry's tail avoids the earlier entry, contradicting its
necessity. For each additional absorbed group with a fixed entry from
outside $W$, that entry ends in $P$. The last retained entrance on a
path to its non-$P$ vertex is the same entry. The remaining segment
must use a variable arc inside that group. Its head is outside $M$,
so these extra charges are disjoint from the first charges and from
actual entries. This works even when no groups survive.

With $t=q-a$, the two cost estimates before substituting for $q$ are
$3q+2h-2k+m-a-1$ and $3q+4h-2k+a-m-\ell-1$. Their mean is
$3(q+h)-2k-1-\ell/2\le k+3s-1-\ell/2$. Finally the two upper bounds
on $2\delta-3\tau$ sum to $-2$, so one is at most $-1$.

**Theorem 5 and Lemma 6, lines 262–376.** The largest core index is
$3r-1<k$. Shared targets of ordinary and branching routes use different
edges. Each pair has $p$ arrows each way and $k-p\ge p$ internal copies.
Complete core routes can be realized simultaneously as edge-disjoint
undirected paths. The five possible continuations from $x$ force a
repetition. The selected shores are nonadjacent. The direct completion
of a witness works on a square of side $k-1$ with a partial permutation
missing, by cyclically shifting a completion of the forbidden positions.

For boundary size at most $T$, complement to at most $k$ core vertices.
At least two would force $2k-2>T$ by the route count. With none, the
unsplit module slack is $a+c+d$ for $b=0$ and $2-a$ for $b=1$.
The forest bound excludes two splits. One split pays at least $k>5$
within its own module. It adds only one hit to other witnesses whose
previous contributions were even. With one core vertex, two splits
cost at least $3k-8>T$ at $k\ge9$, and three or more cost at least
$3(k-2)$. A single split costs at least $2k-2$ because the second
outside-to-outside route, when needed, must cross again on a distinct
edge. With no splits each module loses at most three units against
the singleton baseline. Thus $k-3r\ge3$ suffices, including equality.
The strict integral bound gives covered weight at most cost. Repetitions
and overlaps in a cover can only overcount nonnegative weights.

**Lemma 7 and conclusion, lines 378–441.** For a hypothetical cheaper
cover every retained boundary has size at most integer $T$. The split
block count $(k-1)p+(k-2p)q$ after complementation leaves only
$(0,1),(1,0),(1,1)$. The last saturates $2k-3$ and would leave a
one-edge boundary after rounding, impossible by directional balance.
For a lone port with a noncrossing exterior edge the new boundary adds
that edge. Missing the new boundary forces an internal match at that
port, giving exactly one old hit. Thus covering a lift implies hitting
the projection, hence hitting it twice since its boundary is smaller
than $k$. Rounding needs only unrestricted covers. The disjoint upper
cover lifts intact.

Each replacement adds $k-1$ vertices per side. Expansion at the left
vertices of all $k+2r$ pairs removes all parallelism. The resulting
side size is $k(k+2r+1)+t(k-1)$. The deficit lower bound uses the
already proved upper inequality, not sharpness. The example gives
$(11,15,15)$ at side size 126. The limit of $(6r+3)/(4r+3)$ supplies
both lower limits because $\gamma\le\delta$. No circular dependency.

# Other mathematical concerns

None. Supplementary checks used Python 3.13.7 from the repository root.

~~~text
python -B experiments/check_two_covers.py
python -B experiments/branching_gap.py
~~~

The outputs matched all 10 and 9 recorded rows respectively, in order.
The former covers 733,487 color partitions on seven directed networks and
three specified colorings. The latter checks $(k,r)$ equal to $(9,2)$,
$(10,2)$, $(12,3)$, $(15,4)$, $(18,5)$, $(21,6)$, $(24,7)$, $(27,8)$
and $(33,10)$ by reductions, not explicit enumeration of every shore at
large orders. The separate review also checked 17,920 local module cases
for $9\le k\le18$, seven core positions including the empty case, and
all 256 subsets of eight module vertices. No failures were reported.
These are finite checks, not independent verification of the programs
or a substitute for the quantified proof.

# Exposition and organization

The first cover and its correction are traceable. The most useful local
clarification is at line 211.

~~~tex
Take a rainbow path to the start of a contact from $U$, then the contact
~~~

Specify that a contact is the incoming arc from $U$ to the chosen touched
group, available by the definition at line 172. This is a terminology
suggestion. The proof already has the requisite arc.

# Claim and scope assessment

The abstract, theorem statements and examples agree under the standing
hypotheses. The result neither asserts $\gamma=\delta$ for every host nor
attainment at any finite degree. Lines 449–455 disclose the AI role.
The review checks that statement against the documented workflow, not
against an independent record of all personal contributions.

The Li–Xu threshold convention and order restriction check out. At line 459
the title in the bibliography follows the author manuscript.

~~~tex
X. Li and Z. Xu, Rainbow number of matchings in regular bipartite graphs,
~~~

The published title starts with “The”. This is a minor bibliographic
correction, with no effect on the formula.

# Questions for the authors

Is there prior work on minimizing the decrement when every nonsingleton
class has constant parity across perfect matchings? The precise translation
and unresolved literature checks are in the linked comparison.

# Suggested revisions

1. Add the decrement and transversal baselines and the matching-theoretic
   background to the introduction. Distinguish known ingredients from
   the two-cover estimate and the extremal construction.
2. Define contact on first use and use the published Li–Xu title.

# Overall assessment

The argument survived this internal review. The next check is external
review of the two charging steps and the witness proof, alongside access
to the missing papers. No formal verification or priority is asserted.
