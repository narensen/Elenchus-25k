"""Bind revised records to originals, formal checks and independent dispositions."""
from pathlib import Path
import json,sys,hashlib
from review_coverage import check
p=Path(sys.argv[1]);d=p/'corrected'
assert not check(p) and not check(d)
def digest(f):return hashlib.sha256(f.read_bytes()).hexdigest()
def index(f):
 rows=list(map(json.loads,f.open()))
 idx={r['id']:r for r in rows}
 assert len(idx)==len(rows)
 return idx
base=index(p/'manifest.jsonl')
src=json.loads((d/'sources.json').read_text())
manifest=index(d/'manifest.jsonl')
lean=index(d/'replay.jsonl');prompts=index(d/'prompts_checked.jsonl')
assert src.keys()==manifest.keys()==lean.keys()==prompts.keys()
assert set(src)=={i for i in base if json.loads((p/'review'/f'{i}.json').read_text())['status']=='corrected'}
ledger=[]
for i,h in src.items():
 name=i+'.json';old=p/'review'/name;new=d/'solver'/name;review=d/'review'/name
 assert digest(old)==h['review'] and digest(p/'solver'/name)==h['original']
 x=json.loads(new.read_text());a=json.loads(review.read_text())
 prior=json.loads(old.read_text())
 if 'correction' in prior:
  assert x==prior['correction']
 else:
  payload=p/'recovered'/name
  assert digest(payload)==h['recovered'] and x==json.loads(payload.read_bytes())
  original=json.loads((p/'solver'/name).read_bytes())
  assert x.keys()==original.keys() and all(x[k]==original[k] for k in original if k!='views')
 assert manifest[i].get('mutation_type')==base[i].get('mutation_type')
 keys=('family','source_id','split','lean')
 if base[i].get('mutation_type')=='iff_direction':
  assert base[i]['direction'] in ('mp','mpr') and x['verdict']=='PROVEN'
  assert 'drop' not in base[i] and 'drop' not in manifest[i]
  keys+=('direction',)
 else:
  keys+=('drop',)
 assert all(manifest[i][k]==base[i][k] for k in keys)
 assert lean[i]['sha256']==digest(new)==a['sha256']
 t=x.get('explicit_target') or x['target']
 ok=lean[i]['ok'] and prompts[i]['ok'] and prompts[i]['target']==t and x['views']['translation'].endswith(t)
 assert a['status'] in ('pass','quarantine')
 ledger.append(dict(id=i,status='eligible' if ok and a['status']=='pass' else 'held',verdict=x['verdict'],record_sha256=digest(new),review_sha256=digest(review)))
out=d/'reconciled.jsonl'
data=''.join(json.dumps(x)+'\n' for x in ledger)
if out.exists():assert out.read_text()==data
else:out.write_text(data)
print(len(ledger),sum(x['status']=='eligible' for x in ledger))
