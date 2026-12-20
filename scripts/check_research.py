"""Offline cross-checks for the research snapshot."""
import gzip,hashlib,json,tarfile
from pathlib import Path
root=Path('research')
def rows(p):
    with (gzip.open(p) if p.suffix=='.gz' else p.open()) as f:
        return [json.loads(line) for line in f]
for p in sorted(root.rglob('*.jsonl*')):
    data=rows(p)
    assert data and all(isinstance(r,dict) for r in data)
    print(p,len(data))
modules={r['path']:r['lean_source'] for r in rows(root/'index/modules.jsonl.gz')}
for r in rows(root/'frontier/records.jsonl'):
    s=modules['FormalConjectures/Wikipedia/'+r['module']+'.lean']
    assert 'category research open' in s and 'category research solved' in s
for r in rows(root/'history/records.jsonl'):
    for s in r['sources']:
        if s.startswith('FormalConjectures/'): assert s in modules
a=root/'proofs/rh.tar.gz'
meta=json.loads((root/'proofs/manifest.json').read_text())
assert hashlib.sha256(a.read_bytes()).hexdigest()==meta['sha256']
with tarfile.open(a) as t:
    names=t.getnames()
    assert sum(n.endswith('.lean') for n in names)==meta['lean_files']
    for s in ('LICENSE','NOTICE','ATTRIBUTION.md','src/Main.lean','Challenge.lean'):
        assert any(n.endswith('/'+s) for n in names)
