import json
from pathlib import Path
root=Path('dataset')
out=root/'audited2'
def read(file):
    return map(json.loads,(root/file).read_text().splitlines())
status={}
for domain in 'graphs counting geometry polynomials sequences algebra'.split():
    for r in read(f'audit_{domain}/results.jsonl'):
        key=domain,r['id']
        assert key not in status and r['domain']==domain
        status[key]=r['status']
assert len(status)==600
for folder in ['recheck2','recheck_graphs','algebra_review']:
    if (root/folder/'results.jsonl').exists():
        for r in read(folder+'/results.jsonl'):
            key=r['domain'],r['id']
            assert status[key]=='flag'
            status[key]=r['status']
groups={'train':[],'pending':[]}
seen=set()
for m,row in zip(read('review2/manifest.jsonl'),read('review2/views.jsonl'),strict=True):
    key=m['domain'],m['id']
    seen.add(key)
    passed=status[key]=='pass'
    group=groups['train' if passed else 'pending']
    group.append((row,dict(m,row=len(group)+1,status='audit_pass' if passed else 'pending_recheck')))
assert set(status)-seen=={('algebra','algebra039'),('algebra','algebra097')}
for name,group in groups.items():
    for i,suffix in enumerate(['','.manifest']):
        (out/(name+suffix+'.jsonl')).write_text(''.join(json.dumps(pair[i],ensure_ascii=False)+'\n' for pair in group))
    print(name,len(group))
