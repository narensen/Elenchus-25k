"""Build a small SFT-only natural-number pilot. Requires Lean 4.37.1."""
import json, gzip, subprocess, tempfile
from pathlib import Path

OUT=Path('dataset/v0')
OUT.mkdir(parents=True,exist_ok=True)
# Each explanation covers a particular restored premise and the failing boundary.
notes={
44:('The gap between b and a is positive exactly when b exceeds a.','Equal inputs give difference zero.'),
48:('Substituting c + b for a leaves exactly c after subtracting b.','Choosing c independently lets it differ from the actual remainder.'),
54:('The bound on b ensures that subtracting it from c loses nothing. Adding b back to both sides then gives the desired inequality.','When b exceeds c, the remainder is zero. Even a zero value of a leaves the sum too large.'),
57:('The bound on c keeps both subtractions in the region where their difference is preserved.','Subtracting the larger input sends both values to zero and destroys strict order.'),
59:('Both subtrahends lie between zero and a, where subtracting from a is injective.','Subtracting a itself and subtracting a larger number both give zero.'),
69:('Since c is at most a, write a as (a - c) + c and cancel the common c in the strict inequality.','With b equal to zero the conclusion demands a negative natural number, although a can still be less than c.'),
71:('Adding the two strict inequalities gives a strict inequality between the sums.','A one-unit increase from b to d is offset by a one-unit decrease from a to c.'),
75:('Combining the bounds gives 3a ≤ b + c ≤ 4b ≤ 9b. Cancel the positive factor 3.','With b and c both zero, the remaining bound allows any a.'),
77:('From 3a ≤ b + c and b < 2c we get 3a < 3c. Thus a < c, and adding b < 2c finishes the proof.','At c = 1 the remaining bound permits b = 1. Choosing a = 2 makes the two sides equal.'),
79:('The strict step from a to b followed by the weak step from b to c gives a strict increase overall.','Taking all three values equal satisfies the weak comparison but defeats the strict conclusion.')}
system='Decide the mathematical claim or explain the supplied argument. Use Lean 4 when a certificate is requested. Natural-number subtraction stops at zero.'
records={int(r['name'][1:]):r for r in map(json.loads,open('data/nat/checked.jsonl'))}
ids={records[i]['draft'] for i in notes}
drafts={r['id']:r for r in map(json.loads,gzip.open('data/expanded.jsonl.gz')) if r['id'] in ids}
rows=[]
meta=[]
codes=[]
def add(angle,q,a):
    rows.append({'messages':[{'role':role,'content':s} for role,s in zip(('system','user','assistant'),(system,q,a))]})
    meta.append(dict(row=len(rows),draft=r['draft'],source_id=d['source_id'],angle=angle,split='sft',family='nat_linear_arithmetic',verdict=verdict))
for i,(proof,failure) in notes.items():
    r=records[i]
    d=drafts[r['draft']]
    drop=d['drop'][1]
    seed,cert=r['code'].split('#print')[0].strip().split('\ntheorem ')
    cert='theorem '+cert
    original=seed.split(' : ',1)[1].split(' := by')[0]
    target=r['target']
    prefix,body=target.split(', ',1)
    assert original==prefix+', '+drop+' → '+body
    parts=body.split(' → ')
    expected='∃ '+prefix[2:]+', '+' ∧ '.join(parts[:-1]+['¬ ('+parts[-1]+')','¬ ('+drop+')'])
    assert cert.split(' : ',1)[1].split(' := by')[0]==expected
    witness=', '.join(f'{k} = {v}' for k,v in r['witness'].items())
    for verdict,claim,code,why in [('PROVEN',original,seed,proof),('BROKEN',target,cert,failure)]:
        name=code.split()[1]
        codes.append(code+'\n#print axioms '+name+'\n')
        reason=why if verdict=='PROVEN' else f'Take {witness}. {why}'
        q='Lean 4.37.1, default imports. Decide the claim and provide a proof or an explicit counterexample certificate.\n'+claim
        add(1,q,f'[VERDICT] {verdict}\n[REASONING] {reason}\n[LEAN4_PROOF]\n```lean4\n{code}\n```')
        assert rows[-1]['messages'][2]['content'].split('```lean4\n')[1].split('```')[0]==code+'\n'
        if verdict=='BROKEN':
            add(2,'How would you find a counterexample to this claim?\n'+claim,why+f' Use {witness}. Checking the remaining conditions and the failed conclusion now takes only arithmetic.')
            add(3,f'What role does the premise {drop} play in this theorem?\n'+original,proof+f' Removing it permits {witness}. '+failure)
        add(5,code,reason)
with tempfile.TemporaryDirectory() as tmp:
    p=Path(tmp)/'Batch.lean'
    p.write_text('\n'.join(codes))
    output=subprocess.check_output(['lean','+v4.37.1',p],text=True)
    assert len(output.splitlines())==len(codes)
    for code,line in zip(codes,output.splitlines()):
        assert line.startswith("'"+code.split()[1]+"'")
        assert 'does not depend on any axioms' in line or set(line.split('[')[1].rstrip(']').split(', ')) <= {'propext','Classical.choice','Quot.sound'}
    (OUT/'Batch.lean').write_bytes(p.read_bytes())
    (OUT/'axioms.log').write_text(output)
assert len({r['messages'][1]['content'] for r in rows})==len(rows)
for file,items in [('train',rows),('manifest',meta)]:
    (OUT/(file+'.jsonl')).write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in items))
print(len(rows),len(codes))
