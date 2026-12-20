"""Only export the exact snapshot associated with this source review."""
import hashlib,json
from pathlib import Path
base=Path('research')
for entry in (base/'lesson_audit/snapshot.sha256').read_text().splitlines():
    digest,path=entry.split(None,1)
    if hashlib.sha256(Path(path).read_bytes()).hexdigest()!=digest:
        raise ValueError(f'{path} changed since review')
def read(name):
    return map(json.loads,(base/name).read_text().splitlines())
sources={'tiling':'10504632','kakeya':'2502.17655','bunkbed':'2410.02545','kahn_kalai':'2303.02144'}
records=[]
seen=set()
for i,(row,m,a) in enumerate(zip(read('lessons/review.jsonl'),read('lessons/manifest.jsonl'),read('lesson_audit/results.jsonl'),strict=True),1):
    assert m['row']==a['row']==i and a['status']=='pass' and not m['lean_verified']
    assert sources[m['slug']] in a['source']
    assert [x['role'] for x in row['messages']]==['system','user','assistant']
    seen.add((m['slug'],m['angle']))
    records.append(dict(m,status='model_source_review_pass',audit_source=a['source'],audit_reason=a['reason']))
assert len(seen)==len(records)==20
out=base/'lessons/audited'
out.mkdir(exist_ok=True)
(out/'train.jsonl').write_bytes((base/'lessons/review.jsonl').read_bytes())
(out/'manifest.jsonl').write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in records))
