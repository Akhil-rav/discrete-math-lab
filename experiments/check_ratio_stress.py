"""Stress checks for Lemmas 2 and 4 of sharp_cut_cover_ratio.tex."""
from itertools import combinations, combinations_with_replacement, permutations, product
from math import comb


def hosts(n, k):
    # Normalize the first factor to the identity and order the others.
    perms = list(permutations(range(n)))
    seen = set()
    for rest in combinations_with_replacement(perms, k - 1):
        factors = (perms[0],) + rest
        rows = tuple(sorted(tuple(sorted(r)) for r in zip(*factors)))
        if rows in seen:
            continue
        for p in perms:
            seen.add(tuple(sorted(tuple(sorted(p[j] for j in r)) for r in rows)))
        yield factors


def check_single(n, k):
    # Each edge copy has index factor*n + left endpoint.
    assert 3 <= k <= 5
    count = trials = survivors = 0
    for factors in hosts(n, k):
        count += 1
        right = sum(factors, ())
        slots = [range(i, n*k, n) for i in range(n)]
        incidence = [0] * (n*k)
        size = 0
        for matching in product(*slots):
            if len({right[i] for i in matching}) == n:
                for i in matching:
                    incidence[i] |= 1 << size
                size += 1
        all_matchings = (1 << size) - 1
        near = [set(m) for omit in range(n)
                for m in product(*(slots[:omit] + slots[omit+1:]))
                if len({right[i] for i in m}) == n-1]

        def verify(repeated):
            if not any(m.isdisjoint(repeated) for m in near):
                raise AssertionError((factors, pairs, repeated))

        options = [list(combinations(range(i*n, (i+1)*n), 2)) for i in range(k)]
        for pairs in product(*options):
            trials += 1
            missing = all_matchings
            repeated = set()
            for a, b in pairs:
                repeated.update((a, b))
                missing &= ~(incidence[a] & incidence[b])
            if not missing:
                survivors += 1
                verify(repeated)
            if k == 3:
                continue
            # A further merge must hit the first remaining rainbow matching.
            blocks = list(pairs) + [(i,) for i in range(n*k) if i not in repeated]
            trials += comb(len(blocks), 2)
            first = missing & -missing
            active = []
            for block in blocks:
                mask = 0
                for i in block:
                    mask |= incidence[i]
                if not first or mask & first:
                    active.append((block, mask))
            for (a, ma), (b, mb) in combinations(active, 2):
                if (missing & ~(ma & mb)) == 0:
                    survivors += 1
                    verify(repeated.union(a, b))
    print(n, k, count, trials, survivors, flush=True)


def paired_network(bits):
    # Two copies of the gate network. Switch targets independently on
    # the links of their two directed triangles. Parallel arcs keep IDs.
    edges = []
    for i in range(2):
        a, b, c, d = range(2+4*i, 6+4*i)
        def target(v, bit):
            return v + (4 if i == 0 else -4) if bits[bit] else v
        edges.extend([(0,a), (a,1), (0,b), (b,c), (c,1),
                      (a,target(b,0)), (b,target(d,1)), (d,target(a,2))])
    return edges


def palettes():
    # Five colors per copy, all partial bijections between palettes.
    for n in range(6):
        for positions in combinations(range(5), n):
            for values in permutations(range(5), n):
                other = dict(zip(positions, values))
                pattern = (0,0,1,2,2,3,1,4)
                yield pattern + tuple(other.get(j, 5+j) for j in pattern)


def check_charges():
    total = avoiding = tested = simultaneous = independent = 0
    for bits in product(range(2), repeat=3):
        edges = paired_network(bits)

        def paths(start, allowed, visited, path=()):
            yield start, path
            for i in allowed:
                u, v = edges[i]
                if u == start and v not in visited:
                    yield from paths(v, allowed, visited | {v}, path+(i,))

        routes = list(paths(0, range(16), {0}))
        for colors in palettes():
            total += 1
            rainbow = [(v,p) for v,p in routes if len({colors[i] for i in p}) == len(p)]
            R = {v for v,p in rainbow}
            if 1 in R or len(R) != 9:
                continue
            avoiding += 1
            inside = {i for i,(u,v) in enumerate(edges) if v in R}
            by_color = {}
            for i in inside:
                by_color.setdefault(colors[i], []).append(i)
            fixed = {row[0] for row in by_color.values() if len(row) == 1}
            for choice in product(*by_color.values()):
                H = set(choice)
                reached = {v for v,p in rainbow if H.issuperset(p)}
                U = R - reached
                if not U:
                    continue
                # Compute required sets by deleting each exit representative.
                exits = {i for i,(u,v) in enumerate(edges) if v == 1 and u in reached}
                domains = set()
                for i in exits:
                    f, = H.intersection(by_color[colors[i]])
                    bypass = {v for v,p in rainbow if (H-{f}).issuperset(p)}
                    assert edges[i][0] not in bypass
                    domains.add(frozenset(reached-bypass))
                groups = []
                for D in domains:
                    if any(D < E for E in domains):
                        continue
                    ends = {edges[i][0] for i in exits} & D
                    arcs = {i for i in H if D.issuperset(edges[i])}
                    groups.append({u for u in D if any(v in ends for v,p in paths(u,arcs,{u}))})
                touched = [D for D in groups if any(u in U and v in D for u,v in edges)]
                M = U.union(*touched)
                P = {v for v,p in rainbow if fixed.issuperset(p)
                     and all(edges[i][1] not in M for i in p)}
                W = (R-P).union(*(D for D in groups if D-P))
                charged = {}
                for D in touched:
                    ends = [i for i in exits if edges[i][0] in D]
                    if len(ends) != 1:
                        continue
                    gates = [i for i in fixed if edges[i][0] not in W and edges[i][1] in D]
                    if not gates:
                        continue
                    f, = gates
                    end = edges[ends[0]][0]
                    assert colors[f] == colors[ends[0]]
                    candidates = set()
                    for j,(u,v) in enumerate(edges):
                        if u not in U or v not in D:
                            continue
                        arcs = {i for i in H if D.issuperset(edges[i])}
                        tails = [p for z,p in paths(v,arcs,{v}) if z == end]
                        assert tails
                        for z,p in rainbow:
                            if z == u:
                                for suffix in tails:
                                    walk = p+(j,)+suffix
                                    d = next(i for i in reversed(walk) if i not in fixed)
                                    assert edges[d][0] in W and edges[d][1] in M
                                    assert all(f in q for w,q in rainbow if w == edges[d][1])
                                    candidates.add(d)
                    assert candidates and all(candidates.isdisjoint(c) for c in charged.values())
                    charged[f] = candidates
                tested += len(charged)
                simultaneous += len(charged) >= 2
                independent += len(charged) >= 2 and len(set(colors)) == 10
    assert independent
    print("paired", total, avoiding, tested, simultaneous, independent)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O")
    for n in range(2, 5):
        for k in range(3, 6):
            check_single(n, k)
    check_single(5, 3)
    check_charges()
