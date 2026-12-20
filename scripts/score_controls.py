"""Verdict-only diagnostics for development. Input JSONL with target and verdict."""
import json,sys,random
from collections import defaultdict
from pathlib import Path
refs=list(map(json.loads,Path('paper/pilot/controls.jsonl').open()))
if "--phase2" in sys.argv:
    sys.argv.remove("--phase2")
    refs=list(map(json.loads,Path("phase2/bench/reference.jsonl").open()))
if __name__=='__main__' and '--release3' in sys.argv:
    import hashlib
    sys.argv.remove('--release3')
    root=Path('dataset/release3')
    report=json.loads((root/'overlap.json').read_text())
    assert report['train_sha256']==hashlib.sha256((root/'train.jsonl').read_bytes()).hexdigest()
    refs=[r for r in refs if r['family'] not in report['excluded_families']]
    assert {r['target'] for r in refs}=={json.loads(line)['target'] for line in (root/'control_prompts.jsonl').open()}
def score(predictions):
    truth={r['target']:r for r in refs}
    assert len(truth)==len(refs)
    p={}
    for r in predictions:
        t=r['target']
        if t not in truth or t in p:raise ValueError('Unknown or repeated target')
        p[t]=r['verdict']
    groups=defaultdict(dict)
    for r in refs:
        groups[r['family']][r['role']]=p.get(r['target'])==r['verdict']
    rates={role:sum(v[role] for v in groups.values())/len(groups) for role in ['seed','preserved','flipped']}
    success=[all(v.values()) for v in groups.values()]
    rates.update(families=len(groups),missing=len(truth)-len(p),complete=sum(success)/len(groups))
    return rates
if __name__=='__main__':
    assert score(refs)['complete']==1 and score([])['complete']==0
    if len(sys.argv)>1:
        print(score(map(json.loads,open(sys.argv[1]))))
    else:
        for label in ['BROKEN','PROVEN']:
            print(label,score([dict(target=r['target'],verdict=label) for r in refs]))
