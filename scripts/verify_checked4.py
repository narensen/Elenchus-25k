import json,hashlib,collections
from pathlib import Path
root=Path('dataset/release4_checked')
def read(p):return map(json.loads,p.open())
def rows(p,manifest='train.manifest.jsonl'):
 for i,(m,r) in enumerate(zip(read(p/manifest),read(p/'train.jsonl'),strict=True),1):
  assert i==m['row']
  yield (m['domain'],m['id'],m['angle']),r['messages']
original=dict(rows(Path('dataset/release4')))
proofs={k:v for k,v in rows(Path('dataset/release3'),'manifest.jsonl') if k[2] in (1,4)}
edits=list(read(root/'edits.jsonl'))
removed=list(read(root/'excluded.jsonl'))
for m in removed:
 assert m['angle']==8
 del original[m['domain'],m['id'],8]
for e in edits:
 k,=[k for k in original if k[1:]==(e['id'],e['angle'])]
 msg=next(m for m in original[k] if m['role']==e['role'])
 assert msg['content']==e['old']
 msg['content']=e['new']
checked=dict(rows(root))
assert checked==original and len(checked)==len(list(read(root/'train.jsonl')))
for k,v in checked.items():
 if k[2] in (1,4):assert v[2]['content'].split('```lean4\n')[1]==proofs[k][2]['content'].split('```lean4\n')[1]
results=list(read(Path('dataset/recheck4/results.jsonl')))
flagged={r['id'] for r in results if r['status']=='flag'}
assert len(results)==619 and flagged=={r['id'] for r in edits+removed}|{'geom_box_swap_axes_membership'}
assert any('Angle 1' in reason for x in read(Path('dataset/views4/geometry/rows.jsonl')) if x['id']=='geom_box_swap_axes_membership' for reason in x['issues'])
report=dict(reviewed=len(results),passed=len(results)-len(flagged),flagged=len(flagged),edits=len(edits),excluded=len(removed),metadata_fixes=1,rows=len(checked),angles=collections.Counter(k[2] for k in checked),verdicts=collections.Counter(m['verdict'] for m in read(root/'train.manifest.jsonl') if m['angle']==1),sha256=hashlib.sha256((root/'train.jsonl').read_bytes()).hexdigest())
print(report)
(root/'summary.json').write_text(json.dumps(report,indent=2)+'\n')
