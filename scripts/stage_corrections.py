"""Stage immutable reviewer corrections under a separate manifest for recheck."""
import sys,json,hashlib
from pathlib import Path
from review_coverage import check
p=Path(sys.argv[1]);d=p/'corrected'
assert not check(p)
rows=[];files={};sources={}
for line in (p/'manifest.jsonl').read_text().splitlines():
 r=json.loads(line);i=r['id']
 f=p/'review'/(i+'.json');raw=f.read_bytes();a=json.loads(raw)
 if a['status']!='corrected':continue
 recovered=None
 if 'correction' in a:
  x=a['correction']
 else:
  payload=(p/'recovered'/f.name).read_bytes()
  recovered=hashlib.sha256(payload).hexdigest()
  x=json.loads(payload)
  original=json.loads((p/'solver'/f.name).read_bytes())
  assert x.keys()==original.keys() and all(x[k]==original[k] for k in original if k!='views')
 assert x['id']==i and x['target']==r['lean']['target']
 t=x.get('explicit_target') or x['target']
 assert x['views']['translation'].endswith(t)
 r.update(worker='review_correction',reviewer='independent_recheck',outputs=['solver/'+i+'.json','review/'+i+'.json'])
 rows.append(r);files[i]=(json.dumps(x,ensure_ascii=False)+'\n').encode()
 sources[i]=dict(original=a['sha256'],review=hashlib.sha256(raw).hexdigest())
 if recovered:sources[i]["recovered"]=recovered
assert rows
d.mkdir();(d/'solver').mkdir();(d/'review').mkdir()
(d/'manifest.jsonl').write_text(''.join(json.dumps(r)+'\n' for r in rows))
(d/'sources.json').write_text(json.dumps(sources))
for i,data in files.items():(d/'solver'/(i+'.json')).write_bytes(data)
(d/'solver/DONE').write_text(json.dumps({i:hashlib.sha256(b).hexdigest() for i,b in files.items()}))
print(len(rows))
