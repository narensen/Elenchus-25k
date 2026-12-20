"""Exhaustive independent check of the connected domination counterexample."""
import itertools,json
from pathlib import Path
V=set(range(8))
N={v:{v^1,v^2,v^4} for v in V}
edges=[(v,w) for v in V for w in N[v] if v<w]
assert len(edges)==12 and all(not N[v]&N[w] for v,w in edges)
def connected(S):
    seen={min(S)}
    while True:
        new=seen | (set.union(*(N[x] for x in seen)) & S)
        if new==seen: return seen==S
        seen=new
def minimum(G):
    assert connected(G)
    for k in range(1,len(G)+1):
        for S in itertools.combinations(sorted(G),k):
            if connected(set(S)) and all(N[v].intersection(S) for v in G.difference(S)):
                return S
whole=minimum(V)
deleted={f'{v}-{w}':minimum(V-{v,w}) for v,w in edges}
bound=(len(V)-len(whole))**2/4+len(V)-1
assert len(whole)==4 and bound==11 and all(len(s)==2 for s in deleted.values())
Path('research/history/cube.json').write_text(json.dumps(dict(vertices='three-bit strings as integers',edges=edges,
    minimum_connected_dominating_set=whole,minimum_after_deleting_edge_endpoints=deleted,
    claimed_upper_bound=bound,actual_size=len(edges)),indent=2)+'\n')
