from pathlib import Path
import json,hashlib,collections
root=Path('dataset/recheck4')
def read(p):return map(json.loads,p.open())
def key(r):return r['domain'],r['id']
expected={key(r):r['sha256'] for r in read(root/'checks.jsonl')}
assert len(expected)==619
import sys
indices=list(map(int,sys.argv[1:])) or list(range(8))
assert all(0<=i<8 for i in indices)
seen={}
for i in indices:
 assigned={key(r) for r in read(root/f'input{i}.jsonl')}
 shard=list(read(root/f'reviewer{i}/results.jsonl'))
 assert len(shard)==len(assigned) and {key(r) for r in shard}==assigned
 for r in shard:
  k=key(r)
  assert k not in seen and r['sha256']==expected[k] and r['status'] in ('pass','flag') and r['reason'].strip(),k
  seen[k]=r
if len(indices)==8:assert seen.keys()==expected.keys()
else:expected={k:expected[k] for k in seen}
print('Unique rationales',len({r['reason'] for r in seen.values()}))
groups=collections.defaultdict(dict)
for m,r in zip(*[read(Path('dataset/release4')/f) for f in ['train.manifest.jsonl','train.jsonl']],strict=True):
 if key(m) in expected:groups[key(m)][m['angle']]=r['messages']
for k,h in expected.items():assert hashlib.sha256(json.dumps(groups[k],sort_keys=True,ensure_ascii=False).encode()).hexdigest()==h,k
if len(indices)==8:(root/'results.jsonl').write_text(''.join(json.dumps(seen[k],ensure_ascii=False)+'\n' for k in sorted(seen)))
print(collections.Counter(r['status'] for r in seen.values()))
