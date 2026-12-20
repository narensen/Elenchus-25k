"""Build module-level review lists. Co-location cannot establish theorem equivalence."""
import gzip,json
from pathlib import Path
from collections import defaultdict,Counter
root=Path('research/index')
def read(key):
    return list(map(json.loads,gzip.open(root/(key+'.jsonl.gz'))))
modules={r['path']:r['lean_source'].splitlines() for r in read('modules')}
papers={r['id']:r for r in map(json.loads,(root/'papers.jsonl').read_text().splitlines())}
cites=defaultdict(list)
for row in read('citations'):
    assert row['id'] in papers
    for path in row['modules']:
        assert path in modules
        cites[path].append(row['id'])
claims=defaultdict(list)
links=0
for r in read('claims'):
    p=r['path']
    assert modules[p][r['line']-1].startswith('@[category research '+r['category'])
    claims[p].append(r)
    links+=bool(r['proof_links'])
erdos={r['module']:r for r in read('erdos') if r['module']}
assert set(erdos)<=set(modules)
counts=Counter()
with (root/'families.jsonl').open('w') as f:
    for p,items in sorted(claims.items()):
        tags={r['category'] for r in items}
        recent=[k for k in cites[p] if papers[k]['published'][:4]>='2020']
        state=erdos.get(p,{}).get('status',{}).get('state')
        queues=[]
        if len(tags)==2: queues.append('open_with_related_results')
        if recent and 'solved' in tags: queues.append('recent_citation_and_solved_tag')
        if state in ['disproved','disproved (Lean)']: queues.append('disproof')
        counts.update(queues)
        print(json.dumps(dict(module=p,erdos_status=state,queues=queues,arxiv=cites[p],
            declarations=[r['line'] for r in items],training_eligible=False)),file=f)
print(counts,len(claims),links)
