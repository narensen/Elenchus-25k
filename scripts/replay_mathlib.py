from lean_runtime import run_lean, workers
from pathlib import Path
import json,hashlib,subprocess,re,sys,concurrent.futures
p=Path(sys.argv[1])
rows=list(map(json.loads,(p/'manifest.jsonl').open()))
done=json.loads((p/'solver/DONE').read_text())
assert len(rows)==len(done)==len({r['family'] for r in rows})
def check(r):
 i=r['id']
 raw=(p/'solver'/f'{i}.json').read_bytes()
 assert hashlib.sha256(raw).hexdigest()==done[i]
 x=json.loads(raw)
 assert x['id']==i and r['split']=='sft'

 if x['verdict']=='UNSOLVED':
  return dict(id=x['id'],ok=False,status='UNSOLVED',log=x.get('reason','No certificate'),sha256=done[i])
 assert x['target']==r['lean']['target']
 code=x['code']
 # Permit only this bounded elaboration budget. Compile the original bytes.
 screened=re.sub(r'(?m)^set_option maxHeartbeats 1000000$', '', code, count=1)
 if not (code.startswith('import Mathlib\n') and not re.search(r'#|\b(sorry|admit|native_decide|axiom|unsafe|extern|implemented_by|run_tac|macro|elab|run_meta|set_option)\b',screened)):
  return dict(id=i,sha256=done[i],ok=False,status='SCREEN_REJECTED',log='Blocked syntax or header in code')
 assert x['verdict'] in ('BROKEN','PROVEN')
 broken=x['verdict']=='BROKEN'
 if r.get('mutation_type')=='iff_direction':
  if broken or r['direction'] not in ('mp','mpr') or 'drop' in r:
   return dict(id=i,sha256=done[i],ok=False,log='Invalid equivalence direction or verdict')
  premise,conclusion=('a','b') if r['direction']=='mp' else ('b','a')
  check_target=f"""    unless body.isAppOfArity ``Iff 2 do throwError "expected equivalence"
    let a := body.appFn!.appArg!
    let b := body.appArg!
    let expected ← mkForallFVars xs (← mkArrow {premise} {conclusion})"""
 else:
  check_target="""    let keep ← xs.filterM fun x => do
      return (← x.fvarId!.getUserName).toString != DROP
    unless keep.size + 1 == xs.size do throwError "missing premise"
    let expected ← mkForallFVars keep body""".replace('DROP',json.dumps(r['drop'][0],ensure_ascii=False))
 extra="""
#print axioms claim
#print axioms joint
open Lean Meta
run_meta do
  let src ← getConstInfo (NAME)
  let actual ← getConstInfo `claim
  forallTelescope src.type fun xs body => do
CHECK_TARGET
    unless ← isDefEq actual.type (mkNot expected) do throwError "target mismatch"
""".replace('NAME','Name.anonymous'+''.join((' |>.num '+a if a.isdigit() else ' |>.str '+json.dumps(a)) for a in r['lean']['declaration'].split('.'))).replace('CHECK_TARGET',check_target)
 if not broken:extra=extra.replace('#print axioms joint','').replace('(mkNot expected)','expected')
 q=run_lean(code+extra, 150)
 log=q.stdout+q.stderr
 ok=q.returncode==0
 for name in (['claim','joint'] if broken else ['claim']):
  m=re.search(f"'{name}' (?:does not depend on any axioms|depends on axioms: \\[(.*?)\\])",log,re.S)
  ok=ok and bool(m) and set(re.split(r',\s*',m[1] or ''))<={'','propext','Classical.choice','Quot.sound'}
 return dict(id=i,sha256=done[i],ok=ok,log=log)
with concurrent.futures.ThreadPoolExecutor(workers()) as pool:
 results=list(pool.map(check,rows))
(p/'replay.jsonl').write_text(''.join(json.dumps(x)+'\n' for x in results))
print(sum(x['ok'] for x in results),next((x['log'][-400:] for x in results if not x['ok']),''))
