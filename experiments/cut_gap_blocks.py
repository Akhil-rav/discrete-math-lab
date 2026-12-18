"""Exhaustive checks of the deletion bounds used in the one-vertex proof."""
from itertools import combinations
from math import comb


def masks(m, size):
    for subset in combinations(range(m), size):
        yield sum(1<<i for i in subset)


def check(n, width, budget):
    rows = [((1<<width)-1)<<(width*i) for i in range(n)]
    columns = [sum(1<<(width*i+j) for i in range(n)) for j in range(width)]
    stars = rows + (columns if width==n else [])
    total = blocked = 0
    for count in range(budget+1):
        for deleted in masks(n*width,count):
            total += 1
            # Direct augmenting paths in the surviving graph.
            mate = [-1]*width
            def augment(i, seen):
                available = (rows[i] & ~deleted) >> (width*i)
                while available:
                    j = (available & -available).bit_length()-1
                    available &= available-1
                    if j in seen:
                        continue
                    seen.add(j)
                    if mate[j]<0 or augment(mate[j],seen):
                        mate[j] = i
                        return True
                return False
            if not all(augment(i,set()) for i in range(n)):
                blocked += 1
                assert sum(deleted & star == star for star in stars)==1
    assert total==sum(comb(n*width,i) for i in range(budget+1))
    print(n,width,budget,total,blocked,flush=True)


if __name__=='__main__':
    for n in range(3,6):
        check(n,n,2*n-3)
        check(n,n+1,2*n-2)
