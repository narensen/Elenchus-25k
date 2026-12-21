"""Build one solver record for s24part8 from the manifest target plus supplied content."""
import json, sys
from pathlib import Path

SHARD = Path(__file__).resolve().parents[2]
MANIFEST = SHARD / 'manifest.jsonl'

def row(i):
    for line in MANIFEST.read_text().splitlines():
        r = json.loads(line)
        if r['id'] == i:
            return r
    raise KeyError(i)

def build(i, verdict, code, views, explicit_target=None, reason=None):
    r = row(i)
    rec = {'id': i, 'verdict': verdict, 'target': r['lean']['target']}
    if explicit_target is not None:
        rec['explicit_target'] = explicit_target
    if verdict == 'UNSOLVED':
        rec['reason'] = reason
    else:
        rec['code'] = code
        rec['views'] = views
    return rec

def write(i, rec):
    out = SHARD / 'solver' / 'work' / 'staged' / (i + '.json')
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps(rec, ensure_ascii=False) + '\n')
    print(out)
