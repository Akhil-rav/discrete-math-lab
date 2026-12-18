"""Finite check of the weighted base certificate using explicit edge copies."""

from collections import Counter


def check(k, r):
    if not __debug__:
        raise RuntimeError("Run without -O so certificate checks are enabled")
    assert r >= 1 and k >= r + 3
    h = (k - r) // 2
    j = k - r - h
    s = min(r, h - 1)
    n = k + 2
    x, y, u, v = 0, 1, n, n + 1
    edges = []

    def add(left, right, count=1):
        start = len(edges)
        edges.extend([(left, right)] * count)
        return list(range(start, len(edges)))

    core = {u: add(y, u, j), v: add(y, v, h)}
    heavy_core_edge = core[v][0]
    gadgets = []
    for i, target in enumerate([u] * h + [v] * j + [None] * r, 2):
        left, right = i, n + i
        internal = add(left, right, k - (2 if target is None else 1))[0]
        if target is None:
            ports = add(x, right) + add(left, u) + add(left, v) + add(y, right)
            color = ports[:3]
            witness = ports[:2] + [heavy_core_edge]
        else:
            ports = add(x, right) + add(left, target)
            color = ports
            witness = ports + [core[v if target == u else u].pop()]
        gadgets.append((target, internal, ports, color, witness))

    def mask(indices):
        return sum(1 << i for i in indices)

    degree = Counter(vertex for pair in edges for vertex in pair)
    assert degree == dict.fromkeys(range(2 * n), k)
    stars = [mask(i for i, pair in enumerate(edges) if vertex in pair)
             for vertex in range(2 * n)]

    def boundary(vertices):
        result = 0
        for vertex in vertices:
            result ^= stars[vertex]
        return result

    simple_ids = {pair: i for i, pair in enumerate(edges)}
    witnesses = []
    for target, internal, _, _, active in gadgets:
        matching = active + [entry[1] for entry in gadgets if entry[1] != internal]
        assert len(matching) == n
        assert sorted(vertex for eid in matching for vertex in edges[eid]) == list(range(2 * n))
        witnesses.append((mask(matching), r if target is not None else 2 * r + s))
    assert sum(weight for _, weight in witnesses) == r * (k + r + s)

    def gadget_boundary(entry):
        cut = boundary(edges[entry[1]])
        assert cut == mask(entry[2])
        return cut

    gadget_cover = [gadget_boundary(entry) for entry in gadgets]
    special_vertices = [vertex for target, eid, _, _, _ in gadgets
                        if target is None for vertex in edges[eid]]
    alternate_cover = [boundary([y, u, *special_vertices])]
    alternate_cover += [mask(ports) for target, _, ports, _, _ in gadgets if target == v]
    repeated = [mask(entry[3]) for entry in gadgets]
    for family, expected in ((gadget_cover, k + 2 * r),
                             (alternate_cover, k + r + h - 1),
                             (repeated, k + r)):
        assert sum(family).bit_count() == sum(block.bit_count() for block in family)
        assert sum(block.bit_count() - 1 for block in family) == expected

    # All members of a parallel bundle are interchangeable for these covers
    # and have individually unique colors. Enumerate matching supports here.
    def matchings(left, used):
        if left == n:
            yield 0
            return
        for right in range(n, 2 * n):
            if right not in used and (left, right) in simple_ids:
                edge = 1 << simple_ids[left, right]
                for rest in matchings(left + 1, used | {right}):
                    yield edge | rest

    supports = 0
    for matching in matchings(0, set()):
        for family in (gadget_cover, alternate_cover, repeated):
            assert any((matching & block).bit_count() >= 2 for block in family)
        supports += 1

    # Fix x outside. Consecutive Gray-code shores differ at one vertex.
    cut = 0
    minimum_slack = None
    for step in range(1, 1 << (2 * n - 1)):
        cut ^= stars[(step & -step).bit_length()]
        cost = cut.bit_count() - 1
        charge = sum(weight for matching, weight in witnesses
                     if (matching & cut).bit_count() >= 2)
        slack = r * cost - charge
        assert slack >= 0, (k, r, step, cut, cost, charge)
        minimum_slack = slack if minimum_slack is None else min(slack, minimum_slack)
    print(f"{(k, r)}: {step:,} shores, {supports} matching supports, "
          f"minimum scaled slack {minimum_slack}, cut cost {k + r + s}, "
          f"avoiding deficit {k + r}")


if __name__ == "__main__":
    for degree, specials in ((4, 1), (5, 1), (5, 2), (6, 2),
                             (7, 2), (7, 4), (8, 2), (8, 5), (9, 2)):
        check(degree, specials)
