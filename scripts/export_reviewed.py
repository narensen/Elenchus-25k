import json
from pathlib import Path
root=Path('dataset')
def read(path):
    return map(json.loads,(root/path).open())
audit={}
for d in ['audit_a','audit_b']:
    for r in read(d+'/results.jsonl'):
        key=r['domain'],r['id']
        assert key not in audit
        audit[key]=r['status']
rechecked={}
for r in read('recheck/results.jsonl'):
    key=r['domain'],r['id']
    assert audit[key]=='flag' and key not in rechecked
    rechecked[key]=r['status']
assert set(rechecked)=={k for k,v in audit.items() if v=='flag'}
audit.update(rechecked)
out=root/'audited'
out.mkdir(exist_ok=True)
groups={'train':[],'pending':[]}
seen=set()
for m,row in zip(read('review/manifest.jsonl'),read('review/views.jsonl'),strict=True):
    key=m['domain'],m['id']
    seen.add(key)
    passed=audit[key]=='pass'
    group=groups['train' if passed else 'pending']
    group.append((row,dict(m,row=len(group)+1,status='audit_pass' if passed else 'pending_recheck')))
assert seen==set(audit)
for name,group in groups.items():
    for i,suffix in enumerate(['','.manifest']):
        (out/(name+suffix+'.jsonl')).write_text(''.join(json.dumps(pair[i],ensure_ascii=False)+'\n' for pair in group))
