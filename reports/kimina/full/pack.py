import json,hashlib,random,pickle,collections,textwrap
from pathlib import Path
from transformers import AutoTokenizer
root=Path('../../..')
tok=AutoTokenizer.from_pretrained(Path.home()/'.cache/elenchus/kimina')
dev=[json.loads(l) for l in open(root/'phase2/bench/reference.jsonl')]
test=[dict(goal=r['target'] if r['verdict']=='PROVEN' else '¬ ('+r['target']+')',v=r['verdict'],id=r['id']) for r in dev]
assert len(test)==84
json.dump(test,open('test.data','w'))
for n in ['reference','grind']:
 json.dump([(r['goal'],textwrap.dedent(d['proof'].removeprefix('by')).strip() if n=='reference' else 'grind') for r,d in zip(test,dev)],open(n+'.json','w'))
out=[];seen=set();counts=collections.Counter()
for folder in ['dataset/release4_checked']+[f'phase3/b{i:03}' for i in range(1,10)]:
 d=root/folder
 hashes={line.split()[1]:line.split()[0] for line in open(d/'SHA256SUMS')} if folder.startswith('phase') else {folder+'/train.jsonl':json.load(open(d/'summary.json'))['sha256']}
 for f in ['train.jsonl','train.manifest.jsonl']:
  if folder+'/'+f in hashes:assert hashlib.sha256((d/f).read_bytes()).hexdigest()==hashes[folder+'/'+f]
 for l,t in zip(open(d/'train.jsonl'),open(d/'train.manifest.jsonl'),strict=True):
  r=json.loads(t);m=json.loads(l)['messages'];a=r['angle'];seen.add(r['target_sha256']);counts['rows']+=1
  x=tok.apply_chat_template(m[:2],tokenize=True,add_generation_prompt=True)
  y=tok.encode(m[2]['content'],add_special_tokens=False)+[151645]
  counts['response']+=len(y)
  for j in range(0,len(y),320):
   yy=y[j:j+320];xx=(x+y[:j])[-(1024-len(yy)):]
   out.append((xx,yy,a))
   counts['windows']+=1;counts['processed']+=len(xx+yy)
   if j==0 and len(x)>len(xx):counts['shortened_prompt']+=1
assert len(seen)==2320 and counts['rows']==19892
pickle.dump(out,open('packed.pkl','wb'))
print(counts)
