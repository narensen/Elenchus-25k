"""Record formal replay results only. Semantic review is a separate gate."""
import json,sys,hashlib,collections
from pathlib import Path
p=Path(sys.argv[1])
def read(f):return list(map(json.loads,f.open()))
rows=read(p/'manifest.jsonl')
assert rows==[r for r in read(p.parent/'manifest.jsonl') if r['shard']==p.name]
ids={r['id'] for r in rows}
done=json.loads((p/'solver/DONE').read_text())
assert ids==set(done) and len(ids)==len(rows)
def index(name):
 data=read(p/name)
 assert len(data)==len(ids) and {x['id'] for x in data}==ids
 return {x['id']:x for x in data}
proof=index('replay.jsonl');prompt=index('prompts_checked.jsonl')
counts=collections.Counter();backlog=[]
for r in rows:
 i=r['id'];raw=(p/'solver'/(i+'.json')).read_bytes()
 x=json.loads(raw);a=proof[i];b=prompt[i]
 assert hashlib.sha256(raw).hexdigest()==done[i]==a['sha256'] and i==x['id']
 if x['verdict'] in ('BROKEN','PROVEN') and a['ok'] and b['ok']:
  counts[x['verdict']]+=1
 else:
  counts['held']+=1
  backlog.append(dict(id=i,sha256=done[i],attempts='one solver submission',reason=x.get('reason') or (a['log'] if not a['ok'] else b['log']),next_action='Inspect original binders and diagnostics before separately assigning any repair. Preserve split and family.'))
if backlog:
 f=p/'repair_backlog.jsonl'
 if not f.exists():f.write_text(''.join(json.dumps(x)+'\n' for x in backlog))
 assert {x['id'] for x in read(f)}=={x['id'] for x in backlog}
print(p,dict(counts))
