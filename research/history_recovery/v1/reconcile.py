"""Audit coverage only. Immutable sidecar, no release credit."""
from pathlib import Path
import json,hashlib,collections
R=Path('research/history_night')
D=Path(__file__).parent
def read(p):return json.loads(p.read_bytes())
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
jobs=read(R/'jobs.json')
recover=read(D/'ledger.json')
seen={};pending=[];held=[];counts=collections.Counter()
for k,h in read(R/'plan.json').items():
    d=R/k
    assert sha(d/'manifest.json')==h
    source=sha(d/'source.lean')
    seal=read(d/'DONE') if (d/'DONE').exists() else {}
    manifest=read(d/'manifest.json')
    if seal:assert seal.keys()==manifest.keys()
    for i,m in manifest.items():
        assert i not in seen and m['source_sha256']==source and m['split']=='research_only'
        f=d/(i+'.json')
        if i in recover:
            a=recover[i]
            assert seal[i]=='held' and not f.exists() and sha(Path(a['input']))==a['input_sha256']
            f=Path(a['output']);assert sha(f)==a['sha256']
        elif not f.exists():
            (held if seal.get(i)=='held' else pending).append(i)
            continue
        elif seal:assert seal[i]==sha(f),(k,i)
        x=read(f)
        job=x.get('original_job',x.get('job'))
        assert any(z['job']==job and i in z['ids'] for z in jobs[k])
        assert x['url']==m['url'] and x['source_sha256']==source and x['id']==i
        assert x['reviewed'] is False and x['training_eligible'] is False
        counts[x['status']]+=1
        seen[i]=dict(file=str(f),sha256=sha(f),status=x['status'],job=job)
print(counts,'pending',len(pending),'held',held)
final_ids = sorted(set(read(R/'r1483/manifest.json')) -
                   {i for z in jobs['r1483'][:7] for i in z['ids']})
assert len(final_ids) == 17
final_counts = collections.Counter(seen[i]['status'] if i in seen else 'missing' for i in final_ids)
print('Final 17', final_counts)
if not pending and not held and not read(R/'report.json')['active']:
    assert len(seen)==3775 and len(list(R.glob('r*/DONE')))==1560
    out=D/'coverage.json'
    assert set(recover) <= seen.keys() and 'missing' not in final_counts
    data=json.dumps(dict(counts=counts,final_ids=final_ids,final_counts=final_counts,records=seen),indent=2)+'\n'
    if out.exists():assert out.read_text()==data
    else:
        with out.open('x') as f:f.write(data)
    print(sha(out))
