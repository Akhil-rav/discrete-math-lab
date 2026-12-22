# Prior art for the sharp matching cut-cover ratios

Reviewed 17 December 2026 against [the manuscript](../../papers/sharp_cut_cover_ratio.tex)
at `9ec888a`. This is a bounded literature assessment, not a priority claim.

**Verdict.** No direct prior result or implication establishing the sharp comparison
was found in the checked sources. The specific contribution worth testing with
experts is the conversion to pairwise edge-disjoint boundaries at cost at most
$3\tau-2k$, together with the witnesses attaining the limiting ratio for
*overlapping* covers already on connected simple graphs. Several ingredients,
the unrestricted invariant and the elementary bounds are known.

## What would count as the same result?

For a finite $k$-regular bipartite multigraph with $k\ge1$ and $n\ge2$
vertices per part let $M=nk$ and $A$ be the maximum number of colors
avoiding a rainbow perfect matching. All comparisons are on the **same**
host. The two cut costs minimize the sum of boundary sizes minus the
number of boundaries. Every matching must use two edges in one chosen
boundary. Only $\delta$ requires edge-disjoint boundaries.

* $\tau=M-A=M+1-\mathrm{rb}(G,nK_2)$. If $A_{\rm cut}$ restricts
  each nonsingleton color class to be a full nonempty boundary,
  $\delta=M-A_{\rm cut}$ exactly. Indeed use a distinct color on each
  disjoint cut and private colors elsewhere. Conversely the repeated
  classes of such an avoiding coloring form a disjoint cover of exactly
  its deficit. Overlapping cuts need not give such a partition.
* Equivalently, look for $A_{\rm cut}\ge 3A-2M+2k$, or in the ratio
  form $2A_{\rm cut}\ge3A-M+1$. The second alone would give the strict
  bound but need not give the degree-sensitive one. An existence theorem
  for an avoiding coloring with many colors only gives an upper bound on
  $\tau$. It need not force a lower bound on either cut cost.
* For the hypergraph with vertices $E(G)$ and hyperedges the perfect
  matchings, $\tau$ is exactly the decrement. A **single** set meeting
  all matchings at least twice has minimum size $2k$, by the $k$ factors
  and two same-side stars. In particular one cut costs at least $2k-1$
  and this is attained. A family can be cheaper. On $C_6$ the two
  alternating matchings can each be hit by its own two-edge boundary
  for total cost 2 instead of 3. Merely checking two hits in the union
  loses the same-boundary condition.
* On a connected bipartite matching-covered host, the parity result below
  gives another exact search target. Require each nonsingleton class to
  meet all perfect matchings with constant parity (the parity can differ
  by class). This is precisely the boundary restriction. On disconnected
  regular hosts vary one component matching at a time and unite the
  resulting component shores.
* Sharpness needs ratios tending to $3/2$. A separation, a single example
  or an upper bound with that coefficient alone does not suffice.
  The paper uses $k=3r+3$, $(\tau,\gamma,\delta)=(4r+3,6r+3,6r+3)$.

## Closest results checked in primary text

Numbering here belongs to the linked versions. The links are reading
locators, not retained copies. These are statement comparisons, not
independent refereeing of the source papers.

### Coloring, decrement and transversal bounds

1. X. Li and Z. Xu, [The rainbow number of matchings in regular bipartite
   graphs](https://doi.org/10.1016/j.aml.2009.03.019), *Applied Mathematics
   Letters* 22 (2009), 1525–1528. [Author manuscript](https://cfc.nankai.edu.cn/_upload/article/files/d2/e7/02ad99784f4bbe19008160bb92ce/c5836e13-020f-4f71-aea4-4e0d1b97b178.pdf),
   introduction and Theorems 2.3 and 2.6. Finite simple hosts. For a
   $k$-regular bipartite host of side size $n$ and $1\le m\le n$ the bounds
   on the forcing threshold are $k(m-2)+2$ and $k(m-1)+1$. At $m=n$ these
   give $k\le\tau\le2k-1$. Equality with the lower threshold in Theorem 2.6
   assumes $m\ge2$, $k\ge3$, $n>3(m-1)$, impossible here at $m=n$.
   **Verified** translation and scope. The journal title includes “The”.
2. X. Li, J. Tu and Z. Jin, [Bipartite rainbow numbers of matchings](https://arxiv.org/pdf/math/0610910v1),
   *Discrete Mathematics* 309 (2009), 2575–2578, §§1–2, Theorems 2.3,
   2.5. For $a\ge b\ge m\ge3$, the threshold on $K_{a,b}$ is
   $a(m-2)+2$. Thus for $K_{n,n}$, $n\ge3$, $\tau=2n-1$ and the
   elementary two-star cover forces equality of all three parameters.
   For $K_{2,2}$ the threshold is 3, giving $\tau=2$ and the alternating
   pairs give equality. **Formal corollaries** on these hosts only.
3. C. Bujtás and Z. Tuza, [Approximability of the upper chromatic number
   of hypergraphs](https://arxiv.org/pdf/1310.7964v1), *Discrete Mathematics*
   338 (2015), 1714–1721, §3.1, Proposition 9. For a hypergraph with
   edges of size at least two, the minimum size $t_2$ of a 2-transversal
   satisfies $t_2/2\le\mathrm{dec}\le t_2-1$. Their C-coloring requires a
   repeated vertex color within every hyperedge. **Known after translation**
   for the unrestricted objective. No shore restriction.
4. R. Zenklusen, B. Ries, C. Picouleau, D. de Werra, M.-C. Costa and
   C. Bentz, [Blockers and transversals](https://cedric.cnam.fr/~bentzc/Files/DM_09.pdf),
   *Discrete Mathematics* 309 (2009), 4306–4314. Author PDF, Proposition
   4.6, p. 12. In a simple regular bipartite graph of degree $\Delta$
   with $n$ vertices per part, a minimum $d$-transversal of the maximum
   matchings has size $d\Delta$ for $1\le d\le n$. Maximum means perfect
   here. Take $d=2$. With Proposition 9 this independently recovers the
   baseline, **a formal corollary**, not the family conversion. The direct
   factorization proof also works with parallel copies.
5. H. Lu, Z. Yang and F. Yuan, [Rainbow matchings in edge-colored graphs](https://arxiv.org/pdf/2511.04374v1),
   Theorem 2, for a target of size $m\ge2$ on $N\ge12$, $N\ge2m$.
   This sufficient condition on edge count plus color count cannot apply
   at $N=2m$ even for the complete balanced bipartite host. The left side
   is at most $2m^2$, whereas the required right side is at least
   $\binom{2m}{2}+2+\binom{2m-2}{2}-1>2m^2$ for $m\ge6$.
   **Inapplicable** to the perfect bipartite case.

### Matching structure and proof methods

6. X. Zhao, F. Dong and S. Chen, [On non-feasible edge sets in
   matching-covered graphs](https://arxiv.org/pdf/1812.06240v1), Theorem
   1.3 and Proposition 2.1(i), [journal version](https://doi.org/10.1002/jgt.22555).
   In a bipartite matching-covered graph the parity-constant sets are
   exactly those switching-equivalent to the empty set, hence full shore
   boundaries (including the empty one). Regular connected bipartite
   hosts satisfy the matching-covered hypothesis by factorization.
   **Verified** class restriction, not the price of imposing it.
   J. He, E. Wei, D. Ye and S. Zhai, [On Perfect Matchings in Matching
   Covered Graphs](https://arxiv.org/pdf/1703.05412v2), Theorem 1.1,
   attribute the regular case to [Lukot’ka and Rollová](https://doi.org/10.1002/jgt.22076).
   That original text was not independently checked.
7. F. Lu, N. Kothari, X. Feng and L. Zhang, [Equivalence classes in
   matching covered graphs](https://arxiv.org/pdf/1902.09260v2),
   *Discrete Mathematics* 343 (2020), 111945. Corollary 1.4 identifies
   mutual dependence of two distinct edges with an even 2-cut in a
   bipartite matching-covered graph. The definition before Lemma 1.10
   identifies the port operation as splicing with $K_{k,k}$ at one
   vertex. Lemma 1.10 concerns two simple factors. Lemma 1.11 gives
   matching coverage when both factors are matching covered. Neither
   supplies the cost rounding for split blocks. **Partial overlap**.
8. T. Lengauer and R. E. Tarjan, [A fast algorithm for finding dominators
   in a flowgraph](https://bernsteinbear.com/assets/img/dominators-lengauer-tarjan.pdf),
   *ACM TOPLAS* 1 (1979), 121–141, Theorem 1, p. 122. In a rooted
   flowgraph dominance is ancestry in the dominator tree. Restrict to
   reachable nodes and subdivide each arc separately. Descendants of
   subdivision vertices, restricted to original nodes, give the nested
   or disjoint required sets in §3. **Known after translation**. This
   does not pay for the entries in §4.
9. R. Aharoni, E. Berger, M. Chudnovsky and S. Zerbib,
   [Rainbow paths and large rainbow matchings](https://web.math.princeton.edu/~mchudnov/rainbowpathsandmatchings.pdf),
   arXiv:2012.14992v3, Theorem 1.5(1)–(2). Disjoint $S,T$ and more
   directed $S$–$T$ paths in a sequence than vertices outside $S\cup T$
   force a rainbow-monotone path. The bipartite alternating-path version
   requires more paths than edges of the reference matching. Colors are
   sequence indices. The input is different from an arbitrary coloring
   with bounded deficit. **Adjacent only**.
10. L. Lu and A. Meier, [Anti-Ramsey number of disjoint rainbow bases
    in all matroids](https://arxiv.org/pdf/2110.07144v1), Theorem 3,
    rank at least two. Its flat formula at one base concerns the bases
    of a single matroid. On $C_4$ the two alternating matchings violate
    basis exchange, since swapping just one edge never gives another
    perfect matching. **Inapplicable** via this identification.
11. K. Salem, [An optimal perfect matching with respect to the Clar
    problem in 2-connected plane bipartite graphs](https://match.pmf.kg.ac.rs/electronic_versions/Match63/n2/match63n2_393-400.pdf),
    *MATCH* 63 (2010), 393–400, §2 and Theorem 2.1. For 2-connected
    plane bipartite graphs admitting a perfect matching, the cuts
    cover inner faces, with weight the matching intersection size.
    Different universe and costs. **Adjacent only**.
12. H. Lü, X. Li and H. Zhang, [On anti-Kekulé and s-restricted matching
    preclusion problems](https://arxiv.org/pdf/1706.09321v3), §1 and
    Theorem 2.3. Deleting one edge set to destroy perfect and almost
    perfect matchings subject to component restrictions is a different
    problem. The conditional decision result on bipartite graphs is
    about complexity. **Adjacent only**.

## Unverified leads in order of review priority

* Z. Jin, O. Nweit, K. Wang and Y. Wang, [Anti-Ramsey numbers for
  matchings in regular bipartite graphs](https://doi.org/10.1142/S1793830917500197),
  *Discrete Mathematics, Algorithms and Applications* 9 (2017), 1750019.
  Crossref metadata and abstract only. The restrictions behind the formulas
  are unresolved. Obtain the full paper and check the perfect case and
  its structural lemmas before making a priority claim.
* Z. Jin, W. Zhou, T. Yu and Y. Sun, [Anti-Ramsey number for perfect
  matchings in 3-regular bipartite graphs](https://doi.org/10.1016/j.disc.2024.114011),
  *Discrete Mathematics* 347 (2024), 114011. Indexed publisher introduction
  and abstract only. The reported Theorem 2.5 family maximum $3n-3$
  would give a **minimum** deficit of three over the applicable family.
  The reported Theorem 3.2 maximum $3n-5$ for the 3-edge-connected
  subfamily would imply $\tau\ge5$ for **each** such simple host,
  hence $\tau=\gamma=\delta=5$ by the two-star bound. This is conditional
  on the exact order range and hypotheses. Do not apply the first formula
  indiscriminately to $n=3$, where $K_{3,3}$ has avoiding maximum four.
  Neither theorem text nor proof was independently recovered.
* Z. Jin, [Anti-Ramsey numbers for matchings in 3-regular bipartite
  graphs](https://doi.org/10.1016/j.amc.2016.07.037), *Applied Mathematics
  and Computation* 292 (2017), 114–119. Also R. Li, Y. Ma, Z. Qin and
  Y. Zhao, [Note on the anti-Ramsey number for matching in hypercubes](https://doi.org/10.1016/j.amc.2024.129154),
  ibid. 489 (2025), 129154. Bibliographic leads, no theorem imported.
* Z.-X. Yang and Y.-H. Bai, [A Note on Rainbow Matchings in Edge-Colored
  Bipartite Graphs](https://link.springer.com/article/10.1007/s40305-026-00736-x),
  *Journal of the Operations Research Society of China* 14 (2026),
  1519–1524. The publisher preview describes an edge-plus-color
  hypothesis and cites the 2024 cubic paper. Full statement unavailable.
  Translate any threshold by $e+c=2nk-\tau$ on an extremal coloring.
* Q. Liu, Q. Cui, X. Feng and F. Lu, [A characterization of nonfeasible
  sets in matching covered graphs](https://doi.org/10.1002/jgt.22570),
  *Journal of Graph Theory* 95 (2020), 509–526. Check for simultaneous
  restrictions on families of sets. No theorem inferred from its abstract.

## Search record and limits

Public web and arXiv full-text discovery, primary PDFs, Crossref metadata,
OpenAlex forward citations and selected Semantic Scholar citation lists,
17 December 2026. No lower year cutoff. Mainly English with supplementary
Chinese discovery queries. No licensed full texts or database exports
are included in the repository. The project had no source cache. The
linked readings were checked online without retaining PDF copies.

The forward title screen used the following OpenAlex work IDs and counts.
Records were deduplicated by OpenAlex work ID, not by similar title.
These are search results at the time of the check, not total citation
claims. Requery the works endpoint with filter `cites:WORK_ID` and up to
200 records per page.

| Seed | ID | Returned titles |
|---|---|---:|
| Li–Xu | W2591829030 | 22 |
| Li–Tu–Jin | W1989888546 | 45 |
| Jin, cubic matchings | W2506699369 | 17 |
| Jin et al., regular matchings | W2587496325 | 4 |
| Jin et al., cubic perfect matchings | W4393246585 | 4 |
| Zenklusen et al. | W2067622223 | 67 |
| Lu et al., equivalence classes | W3022029076 | 7 |

There were 166 returned records and 122 distinct IDs. This was a title
screen, not 122 full-text reviews. Other incomplete or empty API replies
were excluded. Semantic Scholar was checked separately for Jin et al.
(2017 and 2024), Zhao et al., Bujtás–Tuza and Yang–Bai. Index lists
differ. Backward checks included Li–Xu to Li–Tu–Jin, Yang–Bai to Jin
and the parity results to Lukot’ka–Rollová. Independent Codex searches
also worked from matroid bases, rainbow paths, hypergraph decrement,
Chinese-language titles and authors rather than relying on the ratio name.

Representative queries, including unsuccessful ones:

~~~text
"cost of cut covers" rainbow perfect matchings "ratio" 3/2
"rainbow perfect matchings" "cut covers"
"anti-Ramsey" "perfect matchings" "edge cuts" 3/2 bipartite
"anti-Ramsey" "perfect matching" "k-regular bipartite" number
"Anti-Ramsey numbers for matchings in regular bipartite graphs" "Nweit"
"rainbow" perfect matching "color deficit" regular graphs cut cost 3τ 2k
"perfect matchings" "upper chromatic number" decrement bipartite edge sets
"decrement" hypergraphs "3/2" C coloring 2-transversals upper chromatic number
"every perfect matching" "at least two edges" transversal blockers classification bipartite chromatic
"anti-Ramsey" "tight cuts" rainbow perfect matching bipartite graphs splicing ratio
"matching preclusion" "anti-Kekulé" regular bipartite graphs cut conditional matching preclusion lower 2k
"color classes" parity invariant perfect matchings "non-feasible" switching-equivalent cuts rainbow
"rainbow" "common bases" anti-Ramsey matroid intersection upper chromatic decrement
"rainbow perfect matching" forbidden pairs "paths" edge cuts minimum pair cover
"正则二部图" "反拉姆齐" 匹配 完美匹配 金泽民
~~~

Direct Google Scholar, MathSciNet and zbMATH searches did not return
usable results here. Metadata and formula indexing can miss relevant
articles, theses, recent papers and general theorems filed under other
invariants. No assertion is made about unpublished work. For a stronger
assessment, obtain the missing articles above, check the references and
citing papers in those databases, and ask matching theorists about the
parity-restricted decrement formulation.

## Full-text follow-up, 17 December 2026

The revised manuscript uses the two Jin papers on regular hosts and
cubic perfect matchings as subject references only. Its numerical
comparisons use the accessible texts linked above. In particular the
Li–Xu locators follow the Nankai manuscript, whose title omits the
initial “The” present in the journal record.

A second pass checked public publisher pages, Crossref links, OpenAlex
locations, Semantic Scholar open-PDF records and title searches including
institutional sites. None supplied a readable full paper for the seven
outstanding items (three Jin papers, Li et al. on hypercubes, Yang–Bai,
Liu et al. and Lukot’ka–Rollová). This describes access during the check,
not the availability of copies elsewhere.

One misleading lead is worth recording. The arXiv link beside the parity
paper on [Lukoťka’s page](https://www.dcs.fmph.uniba.sk/~lukotka/)
led to [a different article on cycle covers](https://arxiv.org/abs/1509.07430).
[Rollová’s conference abstract](https://umv.science.upjs.sk/c%26c/history/15abs.pdf#page=20)
describes minimum representatives under switching. For the parity
equivalence in the draft, use Zhao, Dong and Chen directly. The proof of
the ratio bound is independent of the parity interpretation.

## Follow-up on the missing texts, 21 December 2026

**One range identified indirectly.** The publisher-indexed introduction
to [R. Li, Y. Ma, Z. Qin and Y. Zhao, Theorem 1.3](https://www.sciencedirect.com/science/article/abs/pii/S0096300324006155)
attributes the following statement to reference [5]. The publisher's
[Crossref deposit](https://api.crossref.org/works/10.1016/j.amc.2024.129154)
identifies reference key `10.1016/j.amc.2024.129154_br0050` with
[the Jin–Nweit–Wang–Wang paper](https://doi.org/10.1142/S1793830917500197).
Theorem 1.3 is the numbering in the **citing** paper.

With degree $s\ge3$, side size $p$ and target matching size $q\ge2$,
the reproduced formula for the maximum avoiding color count is
$s(q-2)+1$ when $p>(3-2/s)(q-1)$. This improves the Li–Xu order
threshold, but at $q=p$ we have $p/(p-1)\le2<3-2/s$.
Thus this particular statement cannot apply to our perfect matchings.
The original article may have further results. Its full theorem list,
proofs and structural arguments remain unchecked.

**Index coverage.** OpenAIRE returned records for all seven DOIs,
without an accessible manuscript in the locations checked. The zbMATH
Open API now returned individual records for
[Jin et al. on regular hosts](https://zbmath.org/6722495),
[the cubic perfect case](https://zbmath.org/7851559),
[Jin on cubic hosts](https://zbmath.org/7041578),
[the hypercube paper](https://zbmath.org/8030249),
[Liu et al.](https://zbmath.org/7730977) and
[Lukot’ka–Rollová](https://zbmath.org/6739829).
Only DOI links appeared in their links fields. Some summaries were
unavailable for licensing reasons. The summary for Lukot’ka–Rollová
supports the signed-graph terminology but gives no proof to check.
A Yang–Bai lookup did not yield a usable record here.

The zbMATH title query `ti:"anti-Ramsey" & ti:"regular bipartite"`
returned the three Jin papers. Pairing “anti-Ramsey” with “perfect
matchings” also returned [A. Ghalavand, arXiv:2610.11441](https://arxiv.org/pdf/2610.11441).
The definition on p. 1 and statement following Theorem 1.1 on p. 2
concern replacing a perfect matching target by certain spanning even
linear forests on a complete host. The comparison here keeps the host
and target fixed and restricts how color repetitions are imposed.
Other title queries pairing matching with decrement, or perfect matchings
with cut covers or transversals, returned HTTP 404 and were inconclusive.

No complete text of the seven missing articles was recovered. These
checks narrow one scope question and do not establish priority.
