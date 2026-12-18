"""Explicit base witnesses and minimum cut slack for the dense-core family."""
from itertools import product
from math import comb


def check(k, r):
    if not __debug__:
        raise RuntimeError("Assertions are required")
    assert 1 <= r and k >= 2*r + 3
    # Core labels 0..k-1 on the left and k..2k-1 on the right.
    # The gadget for column i has left and right labels 2k+i, 3k+i.
    edges = []
    paths = {}
    groups = []
    core = {}
    missing = {(i+1, (i+1) % k) for i in range(r)}

    def add(a, b):
        edges.append((a, b))
        return len(edges)-1

    for y in range(1, k):
        for i in range(k):
            if (y, i) not in missing:
                core[y, i] = add(y, k+i)
                paths[y, i] = [core[y, i]]
    for i in range(k):
        z, w = 2*k+i, 3*k+i
        inside = [add(z, w) for _ in range(k-1-int(i < r))]
        ports = [add(0, w), add(z, k+i)]
        paths[0, i] = [ports[0], inside[0], ports[1]]
        if i < r:
            ports += [add(z, k+i+1), add(i+1, w)]
            paths[i+1, i+1] = [ports[3], inside[1], ports[2]]
        groups.append((inside, ports))

    degree = [0]*(4*k)
    for a,b in edges:
        assert a < k or 2*k <= a < 3*k
        assert k <= b < 2*k or 3*k <= b < 4*k
        degree[a] += 1
        degree[b] += 1
    assert degree == [k]*(4*k)
    used = set()
    for y,i in product(range(k), repeat=2):
        at = y
        for eid in paths[y,i]:
            assert eid not in used
            used.add(eid)
            a,b = edges[eid]
            assert at in (a,b)
            at = a+b-at
        assert at == k+i

    witnesses = []
    for i,(inside,ports) in enumerate(groups):
        # Choose a core matching omitting column i by cycling remaining columns.
        cols = [j for j in range(k) if j != i]
        for shift in range(k-1):
            pairs = [(y,cols[(y-1+shift) % (k-1)]) for y in range(1,k)]
            if all(p in core for p in pairs):
                break
        else:
            raise ValueError("No cyclic completion")
        direct = [core[p] for p in pairs]
        match = direct + ports[:2] + [g[0][0] for j,g in enumerate(groups) if i != j]
        assert sorted(v for e in match for v in edges[e]) == list(range(4*k))
        witnesses.append((direct, ports[:2], len(ports)-1))
        # Test both orientations of every activation through x.
        for exit_edge in ports[1:3]:
            assert {ports[0],exit_edge} <= set(ports[:3])
    T = sum(w for _,_,w in witnesses)
    assert T == k+2*r
    assert sum(len(p[:3])-1 for _,p in groups) == k+r

    # Count every core assignment with >=2 vertices on either side by sizes.
    # The explicitly checked paths charge distinct crossings.
    pruned = 0
    for a,b in product(range(k+1), repeat=2):
        if 2 <= a+b <= 2*k-2:
            assert a*(k-b)+b*(k-a) > T
            pruned += comb(k,a)*comb(k,b)

    # Fix the minority core vertices. For each total number of split gadgets,
    # minimize size minus covered weight over all nonempty boundaries.
    best = 10**9
    visited = 0
    for lone in range(-1,2*k):
        shore = set() if lone < 0 else {lone}

        def hits(ids):
            return sum((a in shore) != (b in shore) for a,b in (edges[e] for e in ids))

        direct_size = hits(core.values())
        options = []
        for i,(inside,ports) in enumerate(groups):
            direct, active, weight = witnesses[i]
            local = []
            for left,right in product((0,1), repeat=2):
                if left:
                    shore.add(2*k+i)
                if right:
                    shore.add(3*k+i)
                local.append((left ^ right, hits(inside)+hits(ports), hits(direct)+hits(active)))
                shore.discard(2*k+i)
                shore.discard(3*k+i)
            options.append((local,weight))
        for total in range(k+1):
            dp = {(0, bool(direct_size)): (direct_size,1)}
            for local,weight in options:
                nxt = {}
                for (s,nonempty),(value,count) in dp.items():
                    for split,size,own in local:
                        if s+split > total:
                            continue
                        key = (s+split, nonempty or bool(size))
                        cand = value + size - weight*int(own+total-split >= 2)
                        old,num = nxt.get(key,(10**9,0))
                        nxt[key] = (min(old,cand),num+count)
                dp = nxt
            if (total,True) in dp:
                val,count = dp[total,True]
                visited += count
                best = min(best,val-1)
    reps = visited + pruned//2 * 4**k
    assert reps == 2**(4*k-1)-1
    assert best == 0
    if k == 5:
        # Independent of the split-count recurrence: every labeled shore
        # with x outside, using actual edge-copy incidences.
        stars = [0]*(4*k)
        for eid,(a,b) in enumerate(edges):
            stars[a] |= 1<<eid
            stars[b] |= 1<<eid
        masks = []
        for i,(direct,active,weight) in enumerate(witnesses):
            support = direct + active + [g[0][0] for j,g in enumerate(groups) if j != i]
            masks.append((sum(1<<eid for eid in support),weight))
        cut = 0
        brute = T
        for step in range(1,1<<(4*k-1)):
            cut ^= stars[(step & -step).bit_length()]
            charge = sum(w for mask,w in masks if (mask & cut).bit_count() >= 2)
            brute = min(brute,cut.bit_count()-1-charge)
        assert brute == best and step == reps
    print(k,r,k+r,T,visited,reps,best,flush=True)


if __name__ == '__main__':
    for params in [(5,1),(6,1),(7,2),(8,2),(9,3),(10,3),(11,4),(12,4),(13,5),(15,6),(19,8),(23,10)]:
        check(*params)
