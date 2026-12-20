"""Check provenance and select a deterministic cross-domain inspection sample."""
import gzip, json, sys
from collections import Counter
from pathlib import Path
from day1 import REV, hints, mask

assert hints(' (a b : x ≤ y) (z : ℕ) : True') == [['a','x ≤ y'],['b','x ≤ y']]
assert hints(' (f : ℕ → ℕ) : ∀ (h : True), True') == []
assert mask('/- /- abc -/ xyz -/ok').strip() == 'ok'
root = Path(sys.argv[1])
assert root.name == 'mathlib4-'+REV
assert hints(" : P ↔ ∃ (hU₁ : Dense U) (hU₂ : U ≤ f.domain), Q") == []
seen, signatures, sample = set(), set(), {}
counts = Counter()
last = None
for r in map(json.loads,gzip.open('data/day1.jsonl.gz')):
    assert r['revision']==REV and r['status']=='unverified' and r['id'] not in seen
    seen.add(r['id'])
    if last != r['path']:
        last = r['path']
        lines = (root/last).read_text().split('\n')
        counts['files']+=1
    sig = r['signature']
    assert '\n'.join(lines[r['line']-1:r['line']+sig.count('\n')]).startswith(sig)
    signatures.add(' '.join(sig.split()))
    counts[r['tier']]+=1
    counts['hints']+=len(r['hypotheses'])
    if r['tier']=='multiple':
        domain = last.split('/')[1]
        if domain not in sample or sample[domain]['id']>r['id']: sample[domain]=r
with open('data/day1-review.jsonl','w') as f:
    for k in sorted(sample): print(json.dumps(sample[k],ensure_ascii=False),file=f)
print(counts,len(seen),len(signatures),len(sample))
