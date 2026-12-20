"""Run after check_phase2.py and alpha_check.py --phase2."""
import json,hashlib,random,collections
from pathlib import Path
p=Path('phase2/bench')
def read(f):return list(map(json.loads,(p/f).open()))
def write(f,rows):(p/f).write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows))
checks=read('checks.jsonl')
audit={r['id']:r for r in read('audit/results.jsonl')}
assert len(checks)==len(audit)==len(read('audit/results.jsonl'))==50
overlap=json.loads((p/'overlap.json').read_text())
blocked={i.split('/')[1] for pair in overlap['matches'] for i in pair if i.startswith('dev/')}
refs=[];ledger=[]
for x in checks:
 i=x['id'];a=audit[i]
 assert x['sha256']==a['sha256']
 reasons=[]
 if not x['ok']:reasons.append('Lean')
 if i in blocked:reasons.append('overlap')
 if a['status']!='pass':reasons.append(a['reason'])
 if not reasons:refs.extend(x['claims'])
 ledger.append(dict(id=i,sha256=x['sha256'],status='quarantined' if reasons else 'verified',reasons=reasons))
assert len(refs)==3*sum(r['status']=='verified' for r in ledger)==len({' '.join(r['target'].split()) for r in refs})
prompts=[dict(target=r['target']) for r in refs]
random.Random(2027).shuffle(prompts)
write('reference.jsonl',refs)
write('prompts.jsonl',prompts)
write('dispositions.jsonl',ledger)
assert read('reference.jsonl')==refs and read('prompts.jsonl')==prompts
score=dict(split='development',families=collections.Counter(r['status'] for r in ledger),claims=len(refs),verdicts=collections.Counter(r['verdict'] for r in refs))
print(score)
(p/'scorecard.json').write_text(json.dumps(score,indent=2)+'\n')
