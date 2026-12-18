"""Check routed base graphs, paths and all cut weights by exact local enumeration."""
from itertools import product
from math import comb


def check(k, r):
    if not __debug__:
        raise RuntimeError("Run without -O")
    assert r >= 2 and k >= 3*r + 3
    # Core left labels 0..k-1, right k..2k-1. Each new pair has
    # incoming right and outgoing left vertices, in that order.
    edges, left, right = [], set(range(k)), set(range(k, 2*k))
    units, modules, routes, direct = [], [], {}, {}

    def add(a, b):
        assert a in left and b in right
        edges.append((a, b))
        return len(edges)-1

    def unit(ports):
        i = len(units)
        w = 2*k+2*i
        right.add(w)
        left.add(w+1)
        units.append([add(w+1, w) for _ in range(k-ports)])
        return i

    def enter(i):
        return 2*k+2*i

    def leave(i):
        return enter(i)+1

    for y in range(1, k):
        for j in range(k):
            if y <= r and j == 2*r+y-1:
                continue
            direct[y, j] = add(y, k+j)
            routes[y, j] = [direct[y, j]]

    for i in range(r):
        a,b,c,d = [unit(p) for p in (2,2,1,1)]
        u,v,w = k+2*i, k+2*i+1, k+2*r+i
        xa,ya,au = add(0,enter(a)), add(i+1,enter(a)), add(leave(a),u)
        ab,xb = add(leave(a),enter(b)), add(0,enter(b))
        bc,cv = add(leave(b),enter(c)), add(leave(c),v)
        bd,dw = add(leave(b),enter(d)), add(leave(d),w)
        routes[0,u-k] = [xa,units[a][0],au]
        routes[0,v-k] = [xb,units[b][0],bc,units[c][0],cv]
        routes[i+1,w-k] = [ya,units[a][1],ab,units[b][1],bd,units[d][0],dw]
        modules.append(([a,b,c,d], [[xa,au],[bc,cv],[bd,dw]],
                        [[xa,au],[xa,ab,bc,cv],[xa,ab,bd,dw],[xb,bc,cv],[xb,bd,dw]],
                        [([xa,au],3),([xb,bc,cv],1),([xb,bd,dw],1)]))

    for j in range(2*r,k):
        i = unit(1)
        path = [add(0,enter(i)),add(leave(i),k+j)]
        routes[0,j] = [path[0],units[i][0],path[1]]
        modules.append(([i],[path],[path],[(path,1)]))

    assert len(left) == len(right) == 2*k+2*r
    stars = [0]*(len(left)+len(right))
    for e,(a,b) in enumerate(edges):
        stars[a] |= 1<<e
        stars[b] |= 1<<e
    assert all(s.bit_count()==k for s in stars)
    seen = set()
    for a,j in product(range(k), repeat=2):
        at = a
        for e in routes[a,j]:
            assert e not in seen and at in edges[e]
            seen.add(e)
            at = sum(edges[e])-at
        assert at == k+j

    def mask(seq):
        return sum(1<<e for e in seq)

    cuts, colors, witnesses = [], [], []
    for ids,pairs,paths,active in modules:
        for i in ([ids[0]]+ids[2:]):
            cuts.append(stars[enter(i)] ^ stars[leave(i)])
        colors.extend(map(mask,pairs))
        for path in paths:
            for family in (cuts,colors):
                assert any((mask(path)&c).bit_count()>=2 for c in family)
        group = []
        for path,weight in active:
            j = edges[path[-1]][1]-k
            cols = [c for c in range(k) if c != j]
            for shift in range(k-1):
                pairs = [(y,cols[(y-1+shift)%(k-1)]) for y in range(1,k)]
                if all(p in direct for p in pairs):
                    break
            else:
                raise AssertionError("Core completion failed")
            occupied = {v for e in path for v in edges[e]}
            full = path+[direct[p] for p in pairs]
            full += [unit_edges[0] for i,unit_edges in enumerate(units) if enter(i) not in occupied]
            assert sorted(v for e in full for v in edges[e]) == list(range(len(stars)))
            group.append((mask(full),weight))
        witnesses.append(group)

    T = k+3*r
    for family,budget in ((cuts,T),(colors,k+r)):
        used = 0
        for group in family:
            assert not used & group
            used |= group
        assert used.bit_count()-len(family)==budget
    assert sum(w for group in witnesses for _,w in group)==T

    # All cases with >=2 core vertices on each side pay via the routes.
    large = 0
    for a,b in product(range(k+1), repeat=2):
        if 2 <= a+b <= 2*k-2:
            assert k*(a+b)-2*a*b > T
            large += comb(k,a)*comb(k,b)
    table = []
    for ids,*_ in modules:
        options = []
        for bits in product((0,1),repeat=2*len(ids)):
            cut = splits = 0
            for i,lft,rgt in zip(ids,bits[::2],bits[1::2]):
                if lft:
                    cut ^= stars[leave(i)]
                if rgt:
                    cut ^= stars[enter(i)]
                splits += lft ^ rgt
            options.append((cut,splits))
        table.append(options)

    # Outside its own module each witness uses an internal copy per pair.
    # Two or more splits cover every witness inactive on those pairs.
    # Retain totals 0, 1, 2. Three split pairs alone cost at least 3(k-2)>T.
    best = T
    evaluated = 0
    for lone in range(-1,2*k):
        initial = 0 if lone<0 else stars[lone]
        for total in range(3):
            dp = {(0,bool(initial)):(initial.bit_count(),1)}
            for options,group in zip(table,witnesses):
                nxt = {}
                for cut,split in options:
                    if split>total:
                        continue
                    actual = cut ^ initial
                    cost = actual.bit_count()-initial.bit_count()
                    charge = sum(w for mat,w in group if (mat & actual).bit_count()+total-split>=2)
                    for (prior,nonempty),(val,count) in dp.items():
                        if prior+split>total:
                            continue
                        key = prior+split,nonempty or bool(cut)
                        old,ways = nxt.get(key,(10**9,0))
                        nxt[key] = min(old,val+cost-charge),ways+count
                dp = nxt
            if (total,True) in dp:
                score,count = dp[total,True]
                evaluated += count
                best=min(best,score-1)
    m = len(units)
    assert 3*(k-2)>T
    assert evaluated == (2*k+1)*2**m*sum(comb(m,i) for i in range(3))-1
    all_shores = (large//2+2*k+1)*4**m-1
    assert all_shores == 2**(len(stars)-1)-1 and best==0
    if k == 9:
        # Check the recurrence without local weight formulas. Choose the left
        # vertices, then flip the right memberships at the split pairs.
        from itertools import combinations
        toggle = [stars[leave(i)] ^ stars[enter(i)] for i in range(m)]
        flips = [0] + [stars[enter(i)] for i in range(m)]
        flips += [stars[enter(i)] ^ stars[enter(j)] for i,j in combinations(range(m),2)]
        flat = [item for module in witnesses for item in module]
        count = 0
        minimum = T
        for initial in [0] + stars[:2*k]:
            base = initial
            for step in range(1 << m):
                if step:
                    base ^= toggle[(step & -step).bit_length()-1]
                for flip in flips:
                    boundary = base ^ flip
                    if not boundary:
                        continue
                    count += 1
                    size = boundary.bit_count()
                    if size <= T:
                        hits = sum(w for mat,w in flat if (mat & boundary).bit_count() >= 2)
                        minimum = min(minimum,size-1-hits)
        assert count == evaluated and minimum == best
    print(k,r,k+r,T,len(left)+m*(k-1),evaluated,all_shores,best)


if __name__ == "__main__":
    for params in [(9,2),(10,2),(12,3),(15,4),(18,5),(21,6),(24,7),(27,8),(33,10)]:
        check(*params)
