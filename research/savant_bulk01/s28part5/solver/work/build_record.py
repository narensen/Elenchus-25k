import json, sys
from pathlib import Path

root = Path('.')
shard = root / 'research/savant_bulk01/s28part5'
id_ = sys.argv[1]
verdict = sys.argv[2]
row = next(json.loads(l) for l in (shard / 'manifest.jsonl').read_text().splitlines()
           if json.loads(l)['id'] == id_)
target = row['lean']['target']
views = json.loads((shard / 'solver/work' / f'{id_}.views.json').read_text())
explicit_file = shard / 'solver/work' / f'{id_}.explicit_target.txt'
rec = {'id': id_, 'verdict': verdict, 'target': target}
suffix = target
if explicit_file.exists():
    explicit = explicit_file.read_text()
    rec['explicit_target'] = explicit
    suffix = explicit
views['translation'] = 'Lean 4 proposition: ' + suffix
code = (shard / 'solver/work' / f'{id_}.lean').read_text()
rec['code'] = code
rec['views'] = views
sys.path.insert(0, 'scripts')
from view_preflight import issues
probs = issues(rec)
if probs:
    print('\n'.join(probs))
    raise SystemExit(1)
out = shard / 'solver/work' / f'{id_}.record.json'
out.write_text(json.dumps(rec, ensure_ascii=False))
print('ok', out)
