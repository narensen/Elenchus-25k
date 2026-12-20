"""Keep unreviewed research sketches outside both the Lean set and evaluation."""
import json
from pathlib import Path
out=Path('research/lessons')
rows=[]
seen=set()
for p in sorted(out.glob('*.json')):
    r=json.loads(p.read_text())
    assert r['slug'] not in seen and r['sources']
    seen.add(r['slug'])
    assert sorted(v['angle'] for v in r['views'])==sorted(['statement','prior_limits','breakthrough','proof_map','transfer'])
    for v in r['views']:
        assert all(v[k] for k in ('locator','question','answer'))
        messages=[dict(role='system',content='Explain the cited mathematical result. Identify proof sketches and state restrictions explicitly.'),dict(role='user',content=r['title']+'\n'+v['question']),dict(role='assistant',content=v['answer'])]
        rows.append((dict(messages=messages),dict(row=len(rows)+1,slug=r['slug'],angle=v['angle'],sources=r['sources'],locator=v['locator'],status='pending_source_review',lean_verified=False)))
for i,n in enumerate(['review','manifest']):
    (out/(n+'.jsonl')).write_text(''.join(json.dumps(r[i],ensure_ascii=False)+'\n' for r in rows))
print(len(rows))
