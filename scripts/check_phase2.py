from pathlib import Path
import json, hashlib, subprocess, re, concurrent.futures
def read(p):return list(map(json.loads,Path(p).read_text().splitlines()))
def write(p,rs):Path(p).write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rs))
root=Path('dataset/release4_checked')
bench=Path('phase2/bench')
edits=read('phase2/review/input.jsonl')
audit=read('phase2/review/results.jsonl')
views={r['id']:{} for r in edits}
assert len(views)==len(audit)==10
for m,r in zip(read(root/'train.manifest.jsonl'),read(root/'train.jsonl'),strict=True):
 if m['id'] in views:views[m['id']][str(m['angle'])]=r['messages'][1:]
for r in edits:
 s=r.pop('sha256')
 assert hashlib.sha256(Path("phase2/review/input.jsonl").read_bytes()).hexdigest()=="b8226d255cca4dd946465b5abd011990f5b9c089d1e54b157d28c174b62accaf"
 assert views[r['id']]==r['views']
 assert any(a['id']==r['id'] and a['sha256']==s and a['status']=='pass' for a in audit)
print('10 edits verified')
manifest=read(bench/'manifest.jsonl')
data=[r for p in sorted(bench.glob('*/families.jsonl')) for r in read(p) if p==Path(next(m['path'] for m in manifest if m['id']==r['id']))]
assert len(data)==len(manifest)==len({r['id'] for r in data})==50
def verify(r):
 i=r['id']
 b,h,k,c=[r[f] for f in ('bind','h','k','c')]
 a,d=(h,k) if int(i[-1])%2==0 else (k,h)
 goals=dict(seed=f'∀ {b}, ({a}) → ({d}) → ({c})',preserved=f'∀ {b}, ({h}) → ({c})',flipped=f'∀ {b}, ({k}) → ({c})',inhabited=f'∃ {b}, ({h}) ∧ ({k})',joint=f'∃ {b}, ({k}) ∧ ¬ ({c}) ∧ ¬ ({h})')
 code='';claims=[]
 for role,t in goals.items():
  pr=r[role+'_proof']
  assert pr.startswith('by')
  neg=role=='flipped'
  goal=f'¬ ({t})' if neg else t
  code+=f'theorem chk_{role} : {goal} := {pr}\n#print axioms chk_{role}\n'
  if role in ('seed','preserved','flipped'):claims.append(dict(id='dev/'+i+'/'+role,family=i,role=role,target=t,verdict='BROKEN' if neg else 'PROVEN',proof=pr))
 assert not re.search(r'\b(sorry|admit|unsafe|native_decide|axiom|extern|implemented_by|run_tac|elab|macro|def|import)\b|#',str(r))
 p=subprocess.run(['lean','+v4.37.1','--stdin'],input=code,text=True,capture_output=True,timeout=60)
 log=p.stdout+p.stderr
 ok=p.returncode==0
 for role in goals:
  m=re.search(f"'chk_{role}' (?:does not depend on any axioms|depends on axioms: \\[(.*?)\\])",log,re.S)
  ok=ok and bool(m) and set(re.split(r',\s*',m[1] or ''))<={'','Classical.choice','propext','Quot.sound'}
 return dict(id=i,sha256=hashlib.sha256(json.dumps(r,sort_keys=True,ensure_ascii=False).encode()).hexdigest(),ok=ok,log=log,claims=claims)
with concurrent.futures.ThreadPoolExecutor(4) as pool:checks=list(pool.map(verify,data))
write(bench/'checks.jsonl',checks)
print([r['id'] for r in checks if not r['ok']])
