import json,collections,hashlib
from pathlib import Path
p=Path('phase2/mathlib')
def read(f):return map(json.loads,(p/f).open())
def write(f,rows):(p/f).write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows))
reg={r['source_id']:r for r in read('registry.jsonl')}
assert len(reg)==74270 and len({(r['family'],r['split']) for r in reg.values()})==len({r['family'] for r in reg.values()})
queue=[];seen=set();out=[];prior={}
for name,log in [('manifest','inspect'),('candidates','usage')]:
 for r,line in zip(read(name+'.jsonl'),(p/(log+'.log')).open(),strict=True):
  if line.startswith('reject '):
   _,i,reason=line.split()
   a=dict(id=i,error=reason)
  else:a=json.loads(line)
  assert r['id']==a['id']
  if name=='manifest':
   prior[r['id']]=a
   continue
  if a['id'] in prior:assert prior[a['id']]=={k:v for k,v in a.items() if k!='referenced'}
  assert reg[r['source_id']]['family']==r['family'] and reg[r['source_id']]['split']=='sft'
  status=a.get('error','unused')
  if a.get('referenced'):
   key=' '.join(a['target'].split())
   status='duplicate' if key in seen else 'reserve'
   if status=='reserve' and len(queue)<500:
    status='queued'
    queue.append(dict(**r,lean=a))
   seen.add(key)
  out.append(dict(**a,disposition=status))
assert len(queue)==len({r['family'] for r in queue})==500
out.extend(dict(**a,disposition='superseded') for i,a in prior.items() if i not in {r['id'] for r in out})
assert len(out)==len({r['id'] for r in out})
write('elaboration.jsonl',out)
write('pilot500.jsonl',queue)
print(collections.Counter(r['disposition'] for r in out),len({r['domain'] for r in queue}))
