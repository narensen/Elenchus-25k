import json,hashlib
from collections import Counter,defaultdict
from pathlib import Path
root=Path('dataset/release4')
def read(p):return map(json.loads,p.open())
def records(d,name):
    return zip(read(d/name),read(d/'train.jsonl'),strict=True)
def code(row):
    return row['messages'][2]['content'].split('```lean4\n')[1].split('\n```')[0]
old={(m['domain'],m['id'],m['angle']):code(r) for m,r in records(Path('dataset/release3'),'manifest.jsonl') if m['angle'] in (1,4)}
groups=defaultdict(set)
counts=Counter()
verdicts=Counter()
edited=set()
targets={}
for i,(m,r) in enumerate(records(root,'train.manifest.jsonl'),1):
    k=m['domain'],m['id']
    a=m['angle']
    assert m['row']==i and a not in groups[k]
    groups[k].add(a)
    counts[a]+=1
    if a in (1,4):assert old.pop((*k,a))==code(r)
    if a==1:
        verdicts[m['verdict']]+=1
        targets[k]=r['messages'][1]['content'].split('\n',1)[1]
    if a==7:assert code(r)==targets[k]
    if m.get('post_review_edit','').startswith('coordinator_'):edited.add(k)
assert list(old)==[('integers','int_abs_10',1)]
assert len(groups)==1788 and all({1,2,3,5,6,7,9,10}<=v for v in groups.values())
assert not (root/'pending.jsonl').stat().st_size
report=dict(claims=len(groups),rows=sum(counts.values()),angles=counts,verdicts=verdicts,domains=len(set(d for d,k in groups)),coordinator_corrected_clusters=len(edited),train_sha256=hashlib.sha256((root/'train.jsonl').read_bytes()).hexdigest())
(root/'summary.json').write_text(json.dumps(report,indent=2)+'\n')
print(report)
