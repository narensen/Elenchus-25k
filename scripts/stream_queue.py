"""Durable single producer/single reviewer queue. Run from repo root."""
import ctypes,json,os,select,sys,hashlib
from pathlib import Path
p=Path(sys.argv[1])
rows = list(map(json.loads, (p/'manifest.jsonl').read_text().splitlines()))
if Path('phase3').resolve() in p.resolve().parents and sys.argv[2] in ('submit', 'finish'):
 from family_guard import check_training
 check_training(rows)
ids = [row['id'] for row in rows]
assert len(ids)==len(set(ids))>0
s=p/'solver';v=p/'review'
def digest(f):return hashlib.sha256(f.read_bytes()).hexdigest()
def publish(f,r):
 tmp=f.with_suffix('.tmp')
 tmp.write_text(json.dumps(r,ensure_ascii=False)+'\n')
 os.link(tmp,f)
 tmp.unlink()
def pending():
 for i in ids:
  f=s/(i+'.json');g=v/f.name
  if g.exists():
   assert json.loads(g.read_text())['sha256']==digest(f)
  elif f.exists():return i
 if (s/'DONE').exists():
  assert all((v/(i+'.json')).exists() for i in ids)
  return 'DRAINED'
cmd=sys.argv[2]
if cmd=='next':
 libc=ctypes.CDLL(None)
 fd=libc.inotify_init1(0)
 assert fd>=0 and libc.inotify_add_watch(fd,os.fsencode(s),0x180)>=0
 while not (item:=pending()):
  select.select([fd],[],[])
  os.read(fd,65536)
 print(item)
elif cmd=='finish':
 publish(s/'DONE',{i:digest(s/(i+'.json')) for i in ids})
elif cmd in ('submit','review'):
 r=json.load(sys.stdin);i=r['id']
 assert i in ids
 f=s/(i+'.json')
 if cmd=='review':
  assert r['status'] in ('pass','corrected','quarantine') and r['reason']
  if r['status']=='corrected':
   x=r.get('correction')
   if not isinstance(x,dict) or x.get('id')!=i or not x.get('code') or not x.get('views'):
    raise SystemExit('Attach full corrected record under correction and resubmit review')
  r['sha256']=digest(f)
  publish(v/f.name,r)
 else:
  assert r['verdict'] in ('PROVEN','BROKEN','UNSOLVED')
  from view_preflight import issues
  problems = issues(r)
  if problems:
   print("Preflight: " + " | ".join(problems), file=sys.stderr)
   if (p.parent/'require_preflight').exists():
    raise SystemExit("Not submitted. Fix before sealing.")
  publish(f,r)
else:raise ValueError(cmd)
