"""Generate review-only views for two related historical counterexamples."""
import json,subprocess,tempfile
from pathlib import Path
root=Path('research/history')
source=(root/'Euler.lean').read_text()
rows=[]
for i,(name,n,nums) in enumerate([('fourth',4,[95800,217519,414560,422481]),('fifth',5,[27,84,110,133,144])]):
    code='theorem '+source.split('theorem ')[i+1].split('\n\n')[0]+'\n'
    with tempfile.TemporaryDirectory() as d:
        p=Path(d)/'Verify.lean'
        p.write_text(code+'#print axioms '+name+'\n')
        log=subprocess.check_output(['lean','+v4.37.1',p],text=True)
        assert 'does not depend on any axioms' in log
    question=f'Is it impossible for {n-1} positive integer {name} powers to sum to a positive integer {name} power?'
    equation=' + '.join(f'{x}^{n}' for x in nums[:-1])+f' = {nums[-1]}^{n}'
    reason=f'{equation}. All bases are positive, and the left side has only {n-1} terms.'
    pairs=[(question,'[VERDICT] BROKEN\n[REASONING] '+reason+'\n[LEAN4_PROOF]\n```lean4\n'+code+'```'),
        (question+' Explain the method.',f'One exact equality refutes the universal exclusion. {reason} A finite search returning no matches would leave larger bases unchecked. The proof uses exact arithmetic to avoid rounding.'),
        (question+' Why require positivity?',f'Allowing zero would let us pad 1^{n} with {n-2} zero terms. Positivity excludes that shortcut. The displayed claim still fails because {equation}.'),
        (code,f'The number {nums[-1]} raised to power {n} splits into {n-1} positive powers of that same degree. The proposed lower bound of {n} summands therefore fails.')]
    for q,a in pairs:
        rows.append(dict(messages=[dict(role='system',content='Explain or verify the mathematics in the prompt.'),dict(role='user',content=q),dict(role='assistant',content=a)]))
    assert pairs[0][1].split('```lean4\n')[1].split('```')[0]==code
(root/'review_views.jsonl').write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows))
