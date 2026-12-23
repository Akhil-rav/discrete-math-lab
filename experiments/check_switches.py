"""Test the directed separator argument on all edge partitions of small networks."""
from itertools import product


def partitions(n, seq=(), colors=0):
    if len(seq) == n:
        yield seq
    else:
        for c in range(colors+1):
            yield from partitions(n, seq+(c,), max(c+1, colors))


def check(name, paths, extra=(), cases=None):
    arcs = [edge for path in paths for edge in zip(path, path[1:])] + list(extra)
    k = len(paths)
    assert sorted(u for u,v in extra)==sorted(v for u,v in extra)
    assert all(p[0] == 0 and p[-1] == 1 for p in paths)
    assert all(len(p) == len(set(p)) for p in paths)

    def reach(edges):
        found = {0}
        while True:
            more = {arcs[i][1] for i in edges if arcs[i][0] in found} - found
            if not more:
                return found
            found |= more

    def simple(at, vertices, edges):
        yield vertices, edges
        for i,(u,v) in enumerate(arcs):
            if at == u and v not in vertices:
                yield from simple(v, vertices | {v}, edges+(i,))

    prefixes = list(simple(0, {0}, ()))
    full = [vertices for vertices,_ in prefixes if 1 in vertices]
    count = avoiding = tests = unreachable = mergers = 0
    switches = charged = peak = 0
    for colors in (partitions(len(arcs)) if cases is None else cases):
        assert len(colors)==len(arcs)
        count += 1
        R = set()
        for vertices,prefix in prefixes:
            if len({colors[i] for i in prefix}) == len(prefix):
                R |= vertices
        if 1 in R:
            continue
        avoiding += 1
        s = len(arcs) - len(set(colors)) - k
        inside = [i for i,(u,v) in enumerate(arcs) if u in R and v in R]
        exits = [i for i,(u,v) in enumerate(arcs) if u in R and v not in R]
        classes = {colors[i] for i in inside}
        q = len(exits)
        h = len(inside)-len(classes)
        variable = {i for i in inside if sum(colors[i]==colors[j] for j in inside)>1}
        rows = []
        for selected in product(*[[i for i in inside if colors[i]==c] for c in classes]):
            tests += 1
            H = set(selected)
            chosen = {colors[i]:i for i in H}
            seen = reach(H)
            U = R-seen
            unreachable += bool(U)
            required = set()
            for i in exits:
                u = arcs[i][0]
                if u in seen:
                    region = frozenset(seen - reach(H-{chosen[colors[i]]}))
                    assert u in region
                    required.add(region)
            groups = [a for a in required if not any(a < b for b in required)]
            assert sum(map(len,groups)) == len(set().union(*groups))
            # Trim each region backwards from all exit tails it contains.
            trimmed = []
            for region in groups:
                tails = {arcs[i][0] for i in exits if arcs[i][0] in region}
                while True:
                    more = {arcs[i][0] for i in H if arcs[i][0] in region
                            and arcs[i][1] in tails} - tails
                    if not more:
                        break
                    tails |= more
                assert sum(arcs[i][0] in seen-tails and arcs[i][1] in tails
                           for i in H) == 1
                trimmed.append(tails)
            groups = trimmed
            touched = [a for a in groups if any(u in U and v in a for u,v in arcs)]
            mergers += bool(touched)
            final = [a for a in groups if a not in touched]
            if U:
                final.append(U.union(*touched))
            assert all(any(path & a for a in final) for path in full)
            sizes = [sum((u in a)!=(v in a) for u,v in arcs) for a in final]
            assert all(size > 0 and size%2==0 for size in sizes)
            assert sum(sizes)-len(sizes) <= k+(4 if U else 3)*s
            a = q-len(groups)
            m = len(touched)
            assert sum(sizes)-len(sizes) <= len(groups)+2*s+m-bool(U)
            bundles = {i: set() for i in variable}
            for group in touched:
                targets = [i for i in exits if arcs[i][0] in group]
                if len(targets)>1:
                    continue
                target, = targets
                # Trace one contact back to the last variable arc.
                contact = next(i for i,(u,v) in enumerate(arcs) if u in U and v in group)
                u = arcs[contact][0]
                prefix = next(path for _,path in prefixes if path and arcs[path[-1]][1]==u
                              and len(set(colors[i] for i in path))==len(path))
                tail = arcs[target][0]
                suffix = next(path for _,path in simple(arcs[contact][1], {arcs[contact][1]}, ())
                              if set(path)<=H and all(arcs[i][1] in group for i in path)
                              and (arcs[path[-1]][1] if path else arcs[contact][1])==tail)
                route = prefix+(contact,)+suffix
                seed = next(i for i in reversed(route) if i in variable)
                bundles[seed].add(target)
                charged += 1
            assert m <= a+sum(map(len,bundles.values()))
            rows.append((H,seen,a,m,bundles,groups))
        worst = max(row[2] for row in rows)
        for H,seen,a,m,bundles,groups in rows:
            assert m <= a+2*h*(worst+1)
            for seed,targets in bundles.items():
                if not targets:
                    continue
                peak = max(peak,len(targets))
                alternatives = [row for row in rows if arcs[seed][1] in row[1]]
                assert alternatives
                for _,_,loss,_,_,regions in alternatives:
                    assert len(targets)<=loss+1
                    # Trimming can remove a node, so check common exit membership.
                    assert any(all(arcs[i][0] in region for i in targets) for region in regions)
        if h==1:
            switches += 1
            assert len(rows)==2 and any(m<=a+2 for _,_,a,m,_,_ in rows)
    if cases is not None:
        assert peak >= 2
    print(name,count,avoiding,tests,unreachable,mergers,switches,charged,peak,flush=True)


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('Run without -O')
    check('parallel', [[0,2,1],[0,2,1],[0,3,1]])
    check('diamond', [[0,2,4,1],[0,3,4,1],[0,2,1]])
    check('cycle', [[0,2,3,1],[0,3,2,1],[0,4,1]])
    check('chain', [[0,2,3,4,1],[0,3,1],[0,4,1]])
    check('fork', [[0,2,4,1],[0,3,4,1],[0,5,2,1]])
    check('bridge', [[0,2,3,1],[0,4,3,1],[0,4,2,1]])
    check('twins', [[0,2,3,1],[0,4,3,1],[0,4,5,1],[0,5,1]])
    # A=2,T=3,B=4,P=5,Z=6,W=7,V=8. Extra directed cycle B,V,B.
    check('shared', [[0,2,3,4,1],[0,3,5,1],[0,6,7,8,2,1]],
          [(4,8),(8,4)], ['atbbcppzzwfacv'])
