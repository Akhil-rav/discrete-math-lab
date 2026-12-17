"""Test both separator covers using intersections of all simple path prefixes."""
from itertools import product
from check_switches import partitions


def test(name, paths, cycle=(), cases=None):
    edges = [(u,v) for path in paths for u,v in zip(path,path[1:])] + list(cycle)
    k = len(paths)
    nodes = {v for edge in edges for v in edge}
    for z in nodes:
        assert sum((u==z)-(v==z) for u,v in edges)==k*((z==0)-(z==1))

    def walks(u, vertices, used):
        yield u, vertices, used
        for i,(a,b) in enumerate(edges):
            if u==a and b not in vertices:
                yield from walks(b, vertices|{b}, used|{i})

    paths = list(walks(0,{0},set()))
    complete = [vs for v,vs,_ in paths if v==1]
    count = avoiding = selections = second = charges = absorbed = partial = 0
    merge_count = 0
    for c in partitions(len(edges)) if cases is None else cases:
        assert len(c)==len(edges)
        count += 1
        rainbow = [(v,p) for v,_,p in paths if len({c[i] for i in p})==len(p)]
        R = {v for v,_ in rainbow}
        if 1 in R:
            continue
        avoiding += 1
        inside = {i for i,(u,v) in enumerate(edges) if u in R and v in R}
        exits = [i for i,(u,v) in enumerate(edges) if u in R and v not in R]
        classes = {col: [i for i in inside if c[i]==col] for col in {c[i] for i in inside}}
        fixed = {lst[0] for lst in classes.values() if len(lst)==1}
        h = len(inside)-len(classes)
        s = len(edges)-len(set(c))-k
        assert len(exits)+h<=k+s

        def cost(sets):
            assert all(any(vs & S for S in sets) for vs in complete)
            assert all(edges[i][0] in set().union(*sets) for i in exits)
            sizes = [sum((u in S)!=(v in S) for u,v in edges) for S in sets]
            assert all(z>0 and z%2==0 for z in sizes)
            initial = sum(sizes)-len(sets)
            # Verify the disjoint version by taking connected components
            # of the adjacency graph on the selected shores.
            nonlocal merge_count
            parts = list(sets)
            assert sum(map(len,parts)) == len(set().union(*parts))
            for u,v in edges:
                left = next((D for D in parts if u in D), None)
                right = next((D for D in parts if v in D), None)
                if left is not None and right is not None and left is not right:
                    parts.remove(left)
                    parts.remove(right)
                    parts.append(left | right)
            merge_count += len(sets)-len(parts)
            cuts = [{i for i,(u,v) in enumerate(edges) if (u in D)!=(v in D)}
                    for D in parts]
            assert all(cuts) and len(set().union(*cuts)) == sum(map(len,cuts))
            assert sum(len(C)-1 for C in cuts) <= initial-(len(sets)-len(parts))
            for v,_,path in paths:
                if v==1:
                    assert any(len(path & C)>=2 for C in cuts)
            return initial

        for choice in product(*classes.values()):
            selections += 1
            H = set(choice)
            must = {}
            for v,_,p in paths:
                if p<=H:
                    must[v] = must.get(v,p) & p
            U = R-set(must)
            domains = set()
            for i in exits:
                tail = edges[i][0]
                if tail in U:
                    continue
                f, = H.intersection(classes[c[i]])
                assert f in must[tail]
                domains.add(frozenset(v for v in must if f in must[v]))
            groups = []
            for D in domains:
                if any(D<E for E in domains):
                    continue
                keep = {edges[i][0] for i in exits} & D
                for _ in D:
                    keep |= {edges[i][0] for i in H if edges[i][1] in keep} & D
                groups.append(keep)
            assert len(set().union(*groups))==sum(map(len,groups))
            if not U:
                assert cost(groups)<=k+3*s
                continue
            second += 1
            touched = [D for D in groups if any(u in U and v in D for u,v in edges)]
            rest = [D for D in groups if D not in touched]
            m, a = len(touched), len(exits)-len(groups)
            M = U.union(*touched)
            P = {v for v,vs,p in paths if not vs & M and p<=fixed}
            extra = [D for D in rest if not D<=P]
            W = (R-P).union(*extra)
            absorbed += len(extra)
            for D in extra:
                if any(edges[i][0] not in W and edges[i][1] in D for i in fixed):
                    partial += 1
                    assert any(set(edges[i])<=D for i in inside-fixed)
            # For each fixed gate, find all eligible internal arcs directly.
            # A head qualifies if every rainbow path to it requires the gate.
            used = set()
            for D in touched:
                if sum(edges[i][0] in D for i in exits)!=1:
                    continue
                for f in fixed:
                    if edges[f][0] in W or edges[f][1] not in D:
                        continue
                    eligible = {i for i in inside-fixed if edges[i][0] in W
                                and edges[i][1] in M and all(f in p for v,p in rainbow
                                                           if v==edges[i][1])}
                    assert eligible and not used & eligible
                    used |= eligible
                    charges += 1
            first = cost([M]+rest)
            other = cost([W]+[D for D in rest if D<=P])
            assert first<=k+3*s+m-a-h-1
            assert other<=k+3*s+h+a-m-len(extra)-1
            assert min(first,other)<=k+3*s-1
    print(name,count,avoiding,selections,second,charges,absorbed,partial,merge_count,flush=True)


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('Run without -O')
    test('parallel', [[0,2,1],[0,2,1],[0,3,1]])
    test('diamond', [[0,2,4,1],[0,3,4,1],[0,2,1]])
    test('cycle', [[0,2,3,1],[0,3,2,1],[0,4,1]])
    test('chain', [[0,2,3,4,1],[0,3,1],[0,4,1]])
    test('fork', [[0,2,4,1],[0,3,4,1],[0,5,2,1]])
    test('bridge', [[0,2,3,1],[0,4,3,1],[0,4,2,1]])
    test('twins', [[0,2,3,1],[0,4,3,1],[0,4,5,1],[0,5,1]])
    # A=2,T=3,B=4,P=5,Z=6,W=7,V=8. Extra directed cycle B,V,B.
    test('shared', [[0,2,3,4,1],[0,3,5,1],[0,6,7,8,2,1]],
          [(4,8),(8,4)], ['atbbcppzzwfacv'])
    test('gate', [[0,2,1],[0,3,4,1]], [(2,3),(3,5),(5,2)], ['aabggcbf'])
    test('partial', [[0,2,3,1],[0,4,5,1]], cases=['fbfbgg'])
