"""Recompile exported answers alone, without the paired theorem in scope."""
import json,re,subprocess,tempfile
from pathlib import Path
from collections import Counter
base=Path('dataset/v0')
def load(name):
    return list(map(json.loads,(base/name).read_text().splitlines()))
rows=load('train.jsonl')
meta=load('manifest.jsonl')
counts=Counter()
proofs={}
for i,(row,m) in enumerate(zip(rows,meta,strict=True),1):
    assert i==m['row'] and m['split']=='sft'
    s,q,a=row['messages']
    assert [x['role'] for x in (s,q,a)]==['system','user','assistant']
    assert all(isinstance(x['content'],str) and x['content'] for x in (s,q,a))
    counts[m['angle']]+=1
    key=m['draft'],m['verdict']
    if m['angle']==5:
        assert proofs[key]==q['content']
    if m['angle']!=1: continue
    code=a['content'].split('```lean4\n')[1].split('\n```')[0]
    assert key not in proofs and not re.search(r'\b(sorry|admit|axiom|unsafe|native_decide)\b',code)
    proofs[key]=code
    goal=q['content'].splitlines()[-1]
    stmt=code.split(' : ',1)[1].split(' := by')[0]
    if m['verdict']=='PROVEN':
        assert stmt==goal
    else:
        bind,body=goal.split(', ')
        *premises,conclusion=body.split(' → ')
        assert stmt.startswith('∃ '+bind[2:]+', '+' ∧ '.join(premises+['¬ ('+conclusion+')'])+' ∧ ¬ (')
    with tempfile.TemporaryDirectory() as tmp:
        path=Path(tmp)/'Answer.lean'
        path.write_text(code+'\n#print axioms '+code.split()[1]+'\n')
        log=subprocess.check_output(['lean','+v4.37.1',path],text=True)
        assert 'sorryAx' not in log and log in (base/'axioms.log').read_text()
print(counts,Counter(k[1] for k in proofs))
