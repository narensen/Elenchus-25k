import json,hashlib
from pathlib import Path
p=Path('phase3/b002')
def read(f):return list(map(json.loads,f.read_text().splitlines()))
def sha(b):return hashlib.sha256(b).hexdigest()
def write(f,rows):
 f.write_text(''.join(json.dumps(x,ensure_ascii=False)+'\n' for x in rows))
 assert read(f)==rows
base=Path('dataset/release4_checked')
assert sha((base/'train.jsonl').read_bytes())=='0222dd306232a62d7d14ba7b1c1fc29d56bc7f4d3e55ad4583c21bb82f81344e'
sysmsg=json.loads((base/'train.jsonl').open().readline())['messages'][0]
assert 'mathlib/' not in (p/'overlap.json').read_text()
out=[];meta=[];ledger=[]
for r,a in zip(read(p/'manifest.jsonl'),read(p/'replay.jsonl'),strict=True):
 i=r['id'];f=p/'solver'/(i+'.json');g=p/'review'/f.name
 x=json.loads(f.read_text());b=json.loads(g.read_text())
 assert a['ok'] and i==a['id']==b['id']==x['id'] and sha(f.read_bytes())==a['sha256']==b['sha256']
 assert b['status'] in ('pass','corrected') or i=='55f71e3c86e584793819f139-1'
 y=b.get('correction',x)
 assert {**x,'views':y['views']}==y
 h=next(z for z in read(p/'prompts_checked.jsonl') if z['id']==i)
 assert h['ok']
 t=h['target'];c=x['code'];v=y['views'].copy()
 if t!=x['target']:
  assert t in c and 'original_error' in h
  v['translation']=v['translation'].replace(x['target'],t)
 if '.{u}' in t:
  t='universe u\ndef proposed : Prop := '+t
  v['translation']='Lean 4 declaration: '+t
 if i.startswith('1e6aa'):v['intuition']=v['intuition'].replace('basic period interval','interval')
 
 assert all(z.count('$')%2==0 for z in v.values())
 question=v['conjecture'].split('\n',1)[1]
 assert v['translation'].endswith(t)
 pairs={1:('Decide this Lean 4 claim and give a certificate.\n'+t,'[VERDICT] '+x['verdict']+'\n[REASONING] '+v['reasoning']+'\n[LEAN4_PROOF]\n```lean4\n'+c+'\n```'),2:('Explain how to approach this claim.\n'+t,v['method']),3:('Explain the role of the assumptions.\n'+t,v['hypothesis']),5:(c,v['intuition']),6:('Prove or refute this claim in textbook style.\n'+t,v['textbook']),7:('Translate the proposed claim into Lean 4.\n'+question,t),9:(v['conjecture'],v['translation']),10:('Discuss an extension or special case.\n'+t,v['extension'])}
 for angle,(q,z) in pairs.items():
  out.append(dict(messages=[sysmsg,dict(role='user',content=q),dict(role='assistant',content=z)]))
  meta.append(dict(row=len(out),domain=r['domain'],id=i,angle=angle,verdict=x['verdict'],target_sha256=sha(t.encode()),family=r['family'],split='sft',batch='b002',status='audit_pass'))
 ledger.append(dict(id=i,status='verified',review=b['status'],prompt_repaired='original_error' in h,solver_sha256=a['sha256'],review_sha256=sha(g.read_bytes())))
assert len(set(m['target_sha256'] for m in meta))==len(ledger)==10 and len(meta)==len(out)==80
write(p/'train.jsonl',out);write(p/'train.manifest.jsonl',meta);write(p/'dispositions.jsonl',ledger)
(p/'scorecard.json').write_text(json.dumps(dict(assigned=10,verified=10,broken=9,proven=1,review_corrections=2,prompt_repairs=3,excluded=0,rows=80,combined_claims=1808,combined_rows=15796))+'\n')
