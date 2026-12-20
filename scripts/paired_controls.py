"""Public development controls. All variants must stay with their parent."""
from pathlib import Path
import json,subprocess,tempfile
cases=[
('gap','a b : Nat','a < b','a ≤ b','0 < b - a','0 0'),
('distance','a b : Int','a ≤ b','a ≤ b + 1','0 ≤ b - a','1 0'),
('budget','a b c : Nat','a + b ≤ c','a ≤ c','b ≤ c - a','0 1 0'),
('average','a b c : Int','2 * c = a + b','a + b ≤ 2 * c','a = 2 * c - b','0 0 1'),
('interval','x y : Int','0 ≤ x ∧ x ≤ y','0 ≤ y','x ≤ y + 1','2 0'),
('parity','a b : Nat','a = 2*b','a % 2 = 0','a / 2 = b','0 1'),
('remainder','a b : Nat','a = 3*b + 1','b ≤ a','a % 3 = 1','0 0'),
('minimum','x y z : Int','x ≤ y ∧ x ≤ z','x ≤ y','x ≤ min y z','1 1 0'),
('triangle','a b c : Nat','a + b > c','a + b ≥ c','1 ≤ a + b - c','1 1 2'),
('scaling','a b : Nat','3*a ≤ 2*b','a ≤ b','a + a + a ≤ b + b','1 1'),
('translation','a b c : Nat','a + c = b','a ≤ b','b - a = c','0 0 1'),
('radius','x r : Int','-r ≤ x ∧ x ≤ r','0 ≤ r','x ≤ r','1 0')]
rows=[]
certs=[]
for i,(family,bind,h,k,c,w) in enumerate(cases):
    for kind,parts in [('seed',[h,k] if i%2 else [k,h]),('preserved',[h]),('flipped',[k])]:
        target='∀ '+bind+', '+' → '.join(parts+[c])
        broken=kind=='flipped'
        proof='by intro h; have bad := h '+w+' (by decide); revert bad; decide' if broken else 'by intros; omega'
        prop='¬ ('+target+')' if broken else target
        name=family+'_'+kind
        code=f'theorem {name} : {prop} := {proof}'
        certs.append(code+'\n#print axioms '+name)
        extra={}
        if broken:
            witness=', '.join(w.split())
            joint=f'theorem {name}_joint : ∃ {bind}, ({k}) ∧ ¬ ({c}) ∧ ¬ ({h}) := by exact ⟨{witness}, by decide⟩'
            certs.append(joint+'\n#print axioms '+name+'_joint')
            extra['joint']=joint
        if kind=='seed':
            values={'gap':'0 1','remainder':'1 0','triangle':'1 1 1'}.get(family,' '.join('0' for _ in w.split()))
            example=f"theorem {name}_inhabited : ∃ {bind}, ({h}) ∧ ({k}) := by exact ⟨{', '.join(values.split())}, by decide⟩"
            certs.append(example+'\n#print axioms '+name+'_inhabited')
            extra['nonvacuity']=example
        rows.append(dict(family=family,role=kind,target=target,verdict='BROKEN' if broken else 'PROVEN',code=code,**extra))
out=Path('paper/pilot')
with tempfile.TemporaryDirectory() as d:
    p=Path(d)/'Controls.lean'
    p.write_text('\n\n'.join(certs)+'\n')
    res=subprocess.run(['lean','+v4.37.1',p],text=True,capture_output=True)
    if res.returncode:raise SystemExit(res.stdout+res.stderr)
    assert len(res.stdout.splitlines())==len(certs)
    for line in res.stdout.splitlines():
        assert 'does not depend on any axioms' in line or set(line.split('[')[1].rstrip(']').split(', '))<={'propext','Classical.choice','Quot.sound'}
    (out/p.name).write_bytes(p.read_bytes())
    (out/'controls.jsonl').write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows))
    print(len(rows))
