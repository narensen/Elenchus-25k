from lean_runtime import run_lean, workers
from pathlib import Path
import json,subprocess,concurrent.futures,re,sys
p=Path(sys.argv[1])
def check(f):
 x=json.loads(f.read_text())
 if x['verdict']=='UNSOLVED':
  return dict(id=x['id'],ok=False,status='UNSOLVED',log=x.get('reason','No certificate'))
 code=x['code']
 neg=x['verdict']=='BROKEN'
 m_claim=re.search(r'theorem claim\s*:\s*(.*?)\s*:=\s*by',code,re.S)
 assert m_claim,f'missing theorem claim in {f}'
 t=m_claim.group(1)
 if neg and t.startswith('¬ (') and t.endswith(')'):t=t[3:-1]
 body=code.split('import Mathlib\n',1)[1]
 headers=re.findall(r'^(?:universe|open) [^\n]+',body.split('theorem claim')[0],re.M)
 preamble='import Mathlib\n'+''.join(h+'\n' for h in headers)
 for h in headers:body=body.replace(h+'\n','',1)
 def test(target):
  goal='¬ promptCheck' if neg else 'promptCheck'
  missing=sorted(set(re.findall(r"unknown universe level `([\w']+)`",diagnostics)))
  extra=('universe '+' '.join(missing)+'\n') if missing else ''
  src=preamble+extra+f'def promptCheck : Prop := {target}\n'+body+f'\nexample : {goal} := claim\n'
  q=run_lean(src, 100)
  return q.returncode==0,q.stdout+q.stderr
 proposed=x.get('explicit_target') or x['target']
 diagnostics=''
 ok,log=test(proposed)
 if not ok and 'unknown universe level' in log:
  diagnostics=log
  ok,log=test(proposed)
  preamble+='universe '+' '.join(sorted(set(re.findall(r"unknown universe level `([\w']+)`",diagnostics))))+'\n'
  diagnostics=''
 if not ok:
  valid,err=test(t)
  print(f.stem[:5],log[:130],valid,err[:120] if not valid else '')
  return dict(id=x['id'],preamble=preamble,target=t,ok=valid,original_error=log,log=err)
 return dict(id=x['id'],preamble=preamble,target=proposed,ok=True,log=log)
with concurrent.futures.ThreadPoolExecutor(workers()) as pool:
 rows=list(pool.map(check,[p/"solver"/(json.loads(l)["id"]+".json") for l in (p/"manifest.jsonl").read_text().splitlines()]))
(p/'prompts_checked.jsonl').write_text(''.join(json.dumps(r)+'\n' for r in rows))
