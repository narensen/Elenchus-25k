from replay import run
import json,re,sys,concurrent.futures,pathlib
name=sys.argv[1]
rows=json.load(open(name+'.json'))
scores=json.load(open(name+'.scores'))
goals=json.load(open('external.data'))
assert len(rows)==len(goals)==len(scores)==244
assert [q for q,p in rows]==[r['goal'] for r in goals]
def check(i):
 q,p=rows[i]
 code=f'import Mathlib\nset_option maxHeartbeats 60000\nopen BigOperators Real Nat Topology Rat\ntheorem checkProof {q} := by\n  '+p.strip().replace('\n','\n  ')+'\n#print axioms checkProof\n'
 r=run(code)
 ok=r.returncode==0 and bool(re.search(r"'checkProof' (does not depend on any axioms|depends on axioms: \[(propext|Classical\.choice|Quot\.sound|, )+\])",r.stdout))
 return dict(id=goals[i]['id'],ok=ok,log=r.stdout+r.stderr)
with concurrent.futures.ThreadPoolExecutor(2) as pool:
 results=list(pool.map(check,[i for i,s in enumerate(scores) if s]))
json.dump(results,open(name+'.replay.json','w'),indent=2)
print(name,sum(r['ok'] for r in results),len(results))
