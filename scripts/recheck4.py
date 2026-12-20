import json,hashlib,collections
from pathlib import Path
root=Path('dataset/recheck4')
root.mkdir(exist_ok=True)
src=Path('dataset/release4')
def read(p):return map(json.loads,p.open())
def digest(x):return hashlib.sha256(json.dumps(x,sort_keys=True,ensure_ascii=False).encode()).hexdigest()
def write(p,rows):p.write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows))
groups=collections.defaultdict(dict)
selected=set()
for m,r in zip(read(src/'train.manifest.jsonl'),read(src/'train.jsonl'),strict=True):
 k=m['domain'],m['id']
 groups[k][m['angle']]=r['messages']
 if m.get('post_review_edit','').startswith('coordinator_'):selected.add(k)
assert len(selected)==619
edits=collections.defaultdict(list)
for e in read(src/'edits.jsonl'):edits[e['domain'],e['id']].append(e['angle'])
jobs=[]; checks=[]
for d in sorted({k[0] for k in selected}):
 path=Path('dataset/views4')/d
 audit={x['id']:x for x in read(path.parent/('audit_'+d)/'results.jsonl')}
 rows={x['id']:x for x in read(path/'rows.jsonl')}
 corrections={x['id']:x for x in read(path/'corrections.jsonl')}
 for key in sorted(k for k in selected if k[0]==d):
  i=key[1];v=groups[key];x=rows[i];c=corrections.get(i);a=audit[i]
  if c:
   assert a['status']=='flag' and c['before']==a['sha256'] and digest(x)==c['after']
  else:assert digest(x)==a['sha256'] and a['status']=='pass'
  removal=bool(c and c['fields']==['alternative'] and x['alternative'] is None)
  assert (8 in v)==(x['alternative'] is not None)
  assert {1,2,3,5,6,7,9,10}<=v.keys()
  assert v[7][2]['content']=='```lean4\n'+v[1][1]['content'].split('\n',1)[1]+'\n```'
  assert v[6][1]['content'].endswith(v[9][2]['content']) and v[7][1]['content'].endswith(v[9][2]['content'])
  rec=dict(domain=d,id=i,sha256=digest(v),removed_only=removal,other_edits=edits[key])
  checks.append(rec)
  jobs.append(dict(**rec,fields=c['fields'] if c else ['earlier probability correction'],finding=a['reason'],lean=v[5][1]['content'],target=v[1][1]['content'],prose={j:v[j][2]['content'].split('```lean4')[0] for j in [1,2,3,5,6,8,9,10] if j in v},prompt=v[9][1]['content']))
write(root/'checks.jsonl',checks)
jobs.sort(key=lambda x:(x['removed_only'],x['domain'],x['id']))
for j in range(8):write(root/f'input{j}.jsonl',jobs[j::8])
print(len(checks),sum(r['removed_only'] for r in checks),sum(r['removed_only'] and bool(r['other_edits']) for r in checks))
