#!/usr/bin/env python3
"""Compose a solver record from the manifest row, a code file and a views JSON.

Usage: mk.py ID CODE.lean VIEWS.json OUT.json
The target is copied byte-identically from the manifest lean.target.
The translation view is generated as 'Lean 4 proposition: ' + target.
An optional '_explicit_target' key in the views JSON is moved to explicit_target.
"""
import json
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[5]
shard = Path(__file__).resolve().parents[2]
iid, code_path, views_path, out_path = sys.argv[1:5]
row = next(json.loads(l) for l in (shard / 'manifest.jsonl').read_text().splitlines()
           if json.loads(l)['id'] == iid)
views = json.loads(Path(views_path).read_text())
explicit = views.pop('_explicit_target', None)
target = row['lean']['target']
views['translation'] = 'Lean 4 proposition: ' + target
rec = {'id': iid, 'verdict': row.get('_verdict') or views.pop('_verdict')}
rec['target'] = target
if explicit:
    rec['explicit_target'] = explicit
rec['code'] = Path(code_path).read_text()
rec['views'] = views
Path(out_path).write_text(json.dumps(rec, ensure_ascii=False) + '\n')
print(out_path)
