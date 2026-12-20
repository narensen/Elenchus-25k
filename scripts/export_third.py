import json,hashlib
from pathlib import Path
from collections import Counter
base=Path('dataset')
out=base/'audited3'
out.mkdir(exist_ok=True)
def read(p):
    return map(json.loads,p.read_text().splitlines())
def write(p,data):
    p.write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in data))
status={}
queue=[]
removed=[]
for file in sorted((base/'review3').glob('*.checked.jsonl')):
    d=file.name.split('.')[0]
    audit={r['id']:r for r in read(base/('audit_'+d)/'results.jsonl')}
    records={r['id']:r for r in read(file)}
    assert records.keys()==audit.keys() and len(records)==100
    for k,r in records.items():
        assert 'rejection' not in r and r['domain']==audit[k]['domain']==d
        if r.get('duplicate_of'):
            assert r['duplicate_of'] in records and not records[r['duplicate_of']].get('duplicate_of')
            removed.append(dict(domain=d,id=k,canonical=r['duplicate_of']))
            continue
        status[d,k]=audit[k]['status']
        if status[d,k]!='pass':
            queue.append(dict({a:b for a,b in r.items() if a!='views'},audit_reason=audit[k]['reason']))
write(out/'recheck.jsonl',queue)
write(out/'removed.jsonl',removed)
recheck=base/'recheck3/results.jsonl'
if recheck.exists():
    assert hashlib.sha256((out/'recheck.jsonl').read_bytes()).hexdigest()=='18b362775301a4b3662109372e6eb73b95f51e25ce1f7132329aff2b583be337', 'Changed review queue'
    results=list(read(recheck))
    assert len(results)==len(queue) and {(r['domain'],r['id']) for r in results}=={(r['domain'],r['id']) for r in queue}
    for r in results:
        key=r['domain'],r['id']
        assert status[key]=='flag'
        status[key]=r['status']
# Preserve the exact audited inputs. Apply the coordinator's scoped prose correction
# only after the independent review of the proof and witness.
repair_key=('probability','probability-f28-sure-conditioning-preserves-ratio-broken')
repairs={
    3: ('Dropping sureness of B makes A∧B smaller than A and count B smaller than the sample length.',
        'When B holds throughout the sample, A ∧ B has the same count as A and B has the full sample count. Without this premise, the intersection count can fall or stay equal. On [0, 1], A = {0} and B = {1} are disjoint, so the two products are 0 and 1.'),
    5: ('Conditioning on a genuinely random B changes the ratio.',
        'Conditioning on B can change the frequency of A. Here A holds on one of the two sample points, but the only point satisfying B lies outside A. The frequency drops from one half to zero.'),
}
apply_fix=recheck.exists() and status[repair_key]=='flag'
if apply_fix:
    status[repair_key]='coordinator_corrected'
corrected=set()
groups={'train':[],'pending':[]}
seen=set()
for m,row in zip(read(base/'review3/manifest.jsonl'),read(base/'review3/views.jsonl'),strict=True):
    key=m['domain'],m['id']
    seen.add(key)
    if apply_fix and key==repair_key and m['angle'] in repairs:
        old,new=repairs[m['angle']]
        assert row['messages'][-1]['content']==old
        row['messages'][-1]['content']=new
        corrected.add(m['angle'])
        m['post_review_edit']='coordinator_scope_correction'
    passed=status[key] in ('pass','coordinator_corrected')
    group=groups['train' if passed else 'pending']
    group.append((row,dict(m,row=len(group)+1,status='audit_pass' if passed else 'pending_recheck')))
assert seen==set(status)
assert not apply_fix or corrected==set(repairs)
for name,group in groups.items():
    write(out/(name+'.jsonl'),[row for row,m in group])
    write(out/(name+'.manifest.jsonl'),[m for row,m in group])
    print(name,len(group),Counter(m['verdict'] for _,m in group if m['angle']==1))
print('removed',len(removed))
