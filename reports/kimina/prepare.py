import textwrap
import json,random,hashlib
from pathlib import Path
from collections import defaultdict
root=Path('../../dataset/release4_checked')
assert hashlib.sha256((root/'train.jsonl').read_bytes()).hexdigest()==json.load(open(root/'summary.json'))['sha256']
rows=defaultdict(dict)
for l,t in zip(open(root/'train.jsonl'),open(root/'train.manifest.jsonl'),strict=True):
 t=json.loads(t);m=json.loads(l)['messages'];r=rows[t['target_sha256']];a=t['angle']
 if a==1:
  q=m[1]['content'].removeprefix('Decide this Lean 4 claim and give a certificate.\n')
  r.update(domain=t['domain'],id=t['id'],q=q,v=t['verdict'])
 if a in (1,2,3,5,6):r[str(a)]=m[2]['content']
test=[];train=[]
held={'integers','logic','lists'}
rng=random.Random(71)
for v in ['PROVEN','BROKEN']:
 pool=[]
 for r in rows.values():
  if r['v']!=v:continue
  q=r['q'];s=r['1']
  if len(q)>120 or '\n' in q or ':= by' not in s:continue
  r['goal']=q if v=='PROVEN' else '¬ ('+q+')'
  p=textwrap.dedent(s.split(':= by',1)[1].split(chr(96)*3)[0]).strip()
  if not p or len(p)>180:continue
  r['proof']=p
  pool.append(r)
 rng.shuffle(pool)
 train.extend([r for r in pool if r['domain'] not in held][:80])
 for d in sorted(held):test.extend([r for r in pool if r['domain']==d][:8])
from collections import Counter;print(Counter((r["domain"],r["v"]) for r in test),len(train))
assert len(train)==160 and len(test)==48
assert not {r['q'] for r in train}&{r['q'] for r in test}
for n,rs in [('train',train),('test',test)]:
 json.dump(rs,open(n+'.data','w'),ensure_ascii=False)
 for t in ['reference','grind']:
  json.dump([(r['goal'],r['proof'] if t=='reference' else t) for r in rs],open(n+t+'.json','w'))
