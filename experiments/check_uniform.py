"""Test the directed separator argument on all edge partitions of small networks."""
from itertools import product


def partitions(n, seq=(), colors=0):
    if len(seq) == n:
        yield seq
    else:
        for c in range(colors+1):
            yield from partitions(n, seq+(c,), max(c+1, colors))


def check(name, paths):
    arcs = [edge for path in paths for edge in zip(path, path[1:])]
    k = len(paths)
    nodes = set(sum(paths, []))
    indices = set(range(len(arcs)))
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
    for colors in partitions(len(arcs)):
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
            touched = [a for a in groups if any(u in U and v in a for u,v in arcs)]
            mergers += bool(touched)
            final = [a for a in groups if a not in touched]
            if U:
                final.append(U.union(*touched))
            assert all(any(path & a for a in final) for path in full)
            sizes = [sum((u in a)!=(v in a) for u,v in arcs) for a in final]
            assert all(size > 0 and size%2==0 for size in sizes)
            assert sum(sizes)-len(sizes) <= k+(4 if U else 3)*s
    print(name,count,avoiding,tests,unreachable,mergers,flush=True)


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('Run without -O')
    check('parallel', [[0,2,1],[0,2,1],[0,3,1]])
    check('diamond', [[0,2,4,1],[0,3,4,1],[0,2,1]])
    check('cycle', [[0,2,3,1],[0,3,2,1],[0,4,1]])
    check('chain', [[0,2,3,4,1],[0,3,1],[0,4,1]])
    check('fork', [[0,2,4,1],[0,3,4,1],[0,5,2,1]])
