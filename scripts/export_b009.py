import hashlib
import json
import subprocess
import time
from collections import Counter
from pathlib import Path
from review_coverage import check

p = Path('phase3/b009')
def read(f): return list(map(json.loads, f.read_text().splitlines()))
def sha(b): return hashlib.sha256(b).hexdigest()
def write(f, rows):
    f.write_text(''.join(json.dumps(x, ensure_ascii=False) + '\n' for x in rows))
    assert read(f) == rows

base = Path('dataset/release4_checked')
assert sha((base/'train.jsonl').read_bytes()) == '0222dd306232a62d7d14ba7b1c1fc29d56bc7f4d3e55ad4583c21bb82f81344e'
sysmsg = json.loads((base/'train.jsonl').open().readline())['messages'][0]
assert 'mathlib/' not in (p/'overlap.json').read_text()
assert 'b009/' not in (p/'overlap.json').read_text()

registry = {r['source_id']: r for r in read(Path('phase2/mathlib/registry.jsonl'))}
rows = read(p/'manifest.jsonl')
assert len(rows) == len({r['id'] for r in rows}) == len({r['family'] for r in rows}) == 100

from family_guard import check_training
check_training(rows)
reconciled = {}
for d in sorted(p.glob('s[0-9]')):
    assert not check(d) and read(d/'manifest.jsonl') == [r for r in rows if r['shard'] == d.name]
    if (d/'corrected').exists():
        subprocess.run(['python3', 'scripts/check_revisions.py', str(d)], check=True)
        reconciled[d.name] = {z['id']: z for z in read(d/'corrected/reconciled.jsonl')}

out, meta, ledger = [], [], []
for r in rows:
    i = r['id']
    d = p/r['shard']
    name = i + '.json'
    reg = registry[r['source_id']]
    assert reg['family'] == r['family'] and reg['split'] == r['split'] == 'sft'
    if json.loads((d/'review'/name).read_text())['status'] == 'corrected':
        d = d/'corrected'
    f = d/'solver'/name
    g = d/'review'/name
    x = json.loads(f.read_text())
    b = json.loads(g.read_text())
    entry = dict(
        id=i, mutation_type=r.get('mutation_type','deletion'), shard=r['shard'], path=str(f),
        solver_sha256=sha(f.read_bytes()),
        review_sha256=sha(g.read_bytes()),
        reason=b['reason'],
    )
    if b['status'] == 'quarantine':
        if d.name == 'corrected':
            assert reconciled[r['shard']][i]['status'] == 'held'
        ledger.append(dict(
            **entry, status='quarantined',
            next_action='Separate future repair review',
            attempts=1 + int(d.name == 'corrected'),
        ))
        continue
    if d.name == 'corrected':
        rec = reconciled[r['shard']][i]
        assert rec['status'] == 'eligible' and rec['record_sha256'] == entry['solver_sha256'] and rec['review_sha256'] == entry['review_sha256']
    a = next(z for z in read(d/'replay.jsonl') if z['id'] == i)
    h = next(z for z in read(d/'prompts_checked.jsonl') if z['id'] == i)
    assert a['ok'] and h['ok'] and 'original_error' not in h
    assert a['sha256'] == entry['solver_sha256'] == b['sha256'] and b['status'] == 'pass'
    t = x.get('explicit_target') or x['target']
    c = x['code']
    v = x['views'].copy()
    assert h['target'] == t and v['translation'].endswith(t)
    assert v['conjecture'].startswith('Formulate a precise conjecture for investigation.\n')
    header = h.get('preamble', 'import Mathlib\n')
    t = header + 'def promptCheck : Prop := ' + t
    v['translation'] = t
    assert all(z.strip() and z.count('$') % 2 == 0 and not any(ord(k) < 32 and k != '\n' for k in z) for z in v.values())
    question = v['conjecture'].removeprefix('Formulate a precise conjecture for investigation.').lstrip()
    assert question.strip()
    pairs = {
        1: ('Decide this Lean 4 claim and give a certificate.\n' + t,
            '[VERDICT] ' + x['verdict'] + '\n[REASONING] ' + v['reasoning'] + '\n[LEAN4_PROOF]\n```lean4\n' + c + '\n```'),
        2: ('Explain how to approach this claim.\n' + t, v['method']),
        3: ('Explain the role of the assumptions.\n' + t, v['hypothesis']),
        5: (c, v['intuition']),
        6: ('Prove or refute this claim in textbook style.\n' + t, v['textbook']),
        7: ('Translate the proposed claim into Lean 4.\n' + question, t),
        9: (v['conjecture'], v['translation']),
        10: ('Discuss an extension or special case.\n' + t, v['extension']),
    }
    for angle, (q, z) in pairs.items():
        out.append(dict(messages=[sysmsg, dict(role='user', content=q), dict(role='assistant', content=z)]))
        meta.append(dict(
            row=len(out), domain=r['domain'], id=i, angle=angle, verdict=x['verdict'],
            target_sha256=sha(t.encode()), family=r['family'], split='sft',
            batch='b009', mutation_type=entry['mutation_type'], status='audit_pass',
        ))
    ledger.append(dict(**entry, status='verified', verdict=x['verdict']))

accepted = sum(l['status'] == 'verified' for l in ledger)
assert len(ledger) == 100 and len(out) == len(meta) == 8 * accepted
assert len({m['target_sha256'] for m in meta}) == accepted
for m, z in zip(meta, out, strict=True):
    if m['angle'] == 1:
        x = json.loads(Path(next(l['path'] for l in ledger if l['id'] == m['id'])).read_text())
        assert z['messages'][2]['content'].endswith(x['code'] + '\n```')

write(p/'train.jsonl', out)
write(p/'train.manifest.jsonl', meta)
write(p/'dispositions.jsonl', ledger)
seconds = time.time() - int(subprocess.check_output(['date', '-d', (p/'start.txt').read_text().strip(), '+%s']))
score = dict(
    assigned=100, verified=accepted, excluded=100 - accepted, rows=len(meta),
    by_type=Counter(l["mutation_type"]+"/"+l.get("verdict", "held") for l in ledger),
    verdicts=Counter(l['verdict'] for l in ledger if l['status'] == 'verified'),
    elapsed_seconds=round(seconds), claims_per_hour=round(accepted * 3600 / seconds, 2),
)
print(score)
(p/'scorecard.json').write_text(json.dumps(score, indent=2) + '\n')
