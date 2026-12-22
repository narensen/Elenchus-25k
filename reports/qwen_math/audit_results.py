"""Summarize existing scores without inference. Does not regrade answers."""
from collections import Counter
import json
from math import comb
from pathlib import Path

root = Path(__file__).resolve().parent

def read(arm):
    rows = json.loads((root / f'{arm}.scored.json').read_text())
    items = {r['id']: r for r in rows}
    assert len(rows) == len(items) == 500
    assert all(type(r['correct']) is bool for r in rows)
    return items

a, b = read('qwen'), read('qwen_sft')
assert a.keys() == b.keys()
counts = Counter((a[i]['correct'], b[i]['correct']) for i in a)
lost, gained = counts[True, False], counts[False, True]
n = lost + gained
p = min(1., 2 * sum(comb(n, i) for i in range(min(lost, gained)+1)) / 2**n)
print('both correct', counts[True, True], 'both wrong', counts[False, False])
print('lost', lost, 'gained', gained, 'exact two-sided McNemar p', p)
print('losses with missing SFT box', sum(a[i]['correct'] and not b[i]['answer'] for i in a))
for arm in ('base', 'grpo'):
    path = root.parent / 'kimina' / 'matched' / f'ctx2048_{arm}_ext.replay.json'
    rows = json.loads(path.read_text())
    assert len({r['id'] for r in rows}) == len(rows) and all(r['ok'] for r in rows)
    print('miniF2F validation, 2048 sampled, replayed successes', arm, len(rows))
