"""Search for an avoiding partition directly, without using the claimed lower bounds."""
from itertools import combinations, permutations, product
from functools import lru_cache
import sys


def instance(k, r):
    h = (k-r)//2
    j = k-r-h
    n = k+2
    a = [[0]*n for _ in range(n)]
    a[1][:2] = [j, h]
    for i in range(2, n):
        a[0][i] = 1
        if i < 2+h+j:
            a[i][int(i >= 2+h)] = 1
            a[i][i] = k-1
        else:
            a[i][:2] = [1, 1]
            a[1][i] = 1
            a[i][i] = k-2
    assert all(sum(row)==k for row in a+list(zip(*a)))
    edges = [(i,j) for i,row in enumerate(a) for j,m in enumerate(row) for _ in range(m)]
    return n, edges


def search(k, r, limit):
    n, edges = instance(k,r)
    rows = [[(col,1<<i) for i,(row,col) in enumerate(edges) if row==j] for j in range(n)]
    calls = 0

    h=(k-r)//2
    categories=[range(2,2+h),range(2+h,2+k-r),range(2+k-r,n)]
    maps=[(0,1)+a+b+c for a,b,c in product(*(permutations(cat) for cat in categories))]
    seen = set()
    @lru_cache(maxsize=20000)
    def signature(group,m):
        return tuple(sorted((m[i],m[j]) for b in bits(group) for i,j in [edges[b.bit_length()-1]]))

    def visit(groups):
        nonlocal calls
        key = min(tuple(sorted(signature(g,m) for g in groups)) for m in maps)
        if key in seen:
            return None
        seen.add(key)
        calls += 1
        labels = {bit: group for group in groups for bit in bits(group)}
        choices = [sorted(((j,labels.get(b,b)) for j,b in row),
                          key=lambda item:item[1].bit_count()) for row in rows]

        def find(i,taken,used):
            if i==n:
                return ()
            for j,color in choices[i]:
                if (1<<j)&taken or used&color:
                    continue
                rest = find(i+1, taken|(1<<j), used|color)
                if rest is not None:
                    return (color,)+rest
            return None

        witness = find(0,0,0)
        if witness is None:
            return groups
        if sum(g.bit_count()-1 for g in groups)==limit:
            return None
        # With one merge left it must identify two classes common to
        # every rainbow matching. Test each candidate by temporarily
        # forbidding one of its classes at a time.
        if sum(g.bit_count()-1 for g in groups)==limit-1:
            forced = []
            for index, color in enumerate(witness):
                if len(forced)+len(witness)-index < 2:
                    return None
                probe = sorted(range(n), key=lambda row: sum(not c&color for _,c in choices[row]))
                def possible(i, taken, used):
                    if i==n:
                        return True
                    for j,c in choices[probe[i]]:
                        if not ((1<<j)&taken or used&c) and possible(i+1,taken|(1<<j),used|c):
                            return True
                    return False
                if not possible(0,0,color):
                    forced.append(color)
                    if len(forced)==2:
                        a,b = forced
                        return tuple(sorted([g for g in groups if g!=a and g!=b]+[a|b]))
            return None
        for a,b in combinations(witness,2):
            merged = tuple(sorted([g for g in groups if g!=a and g!=b]+[a|b]))
            result = visit(merged)
            if result is not None:
                return result
        return None

    def bits(mask):
        while mask:
            yield mask & -mask
            mask &= mask-1

    answer = visit(())
    print((k,r,limit),calls,answer,flush=True)
    seen.clear()


if __name__=='__main__':
    for arg in sys.argv[1:]:
        search(*map(int,arg.split(',')))
