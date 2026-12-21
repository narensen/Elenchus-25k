"""Find equal elaborated propositions modulo binder names, before verdict negation."""
import json, subprocess,sys,tempfile
from pathlib import Path
mathlib=sys.argv[1:] in (['--b001'],['--b002'],['--b003'],['--b004'],['--b005'],['--b006'],['--b007'],['--b008'],['--b009'])
batch=sys.argv[1][2:] if mathlib else None
phase2=mathlib or sys.argv[1:]==['--phase2']
if phase2 or sys.argv[1:]==['--release3']:
    root=Path('dataset/release4_checked' if phase2 else 'dataset/release3')
    rows=[]
    for m,r in zip(map(json.loads,(root/('train.manifest.jsonl' if phase2 else 'manifest.jsonl')).open()),map(json.loads,(root/'train.jsonl').open()),strict=True):
        if m['angle']==1:
            rows.append(dict(id=m['domain']+'/'+m['id'],target=r['messages'][1]['content'].split('\n',1)[1]))
    for r in map(json.loads,Path('paper/pilot/controls.jsonl').open()):
        rows.append(dict(id='control/'+r['family']+'/'+r['role'],target=r['target']))
    if phase2:
        assert len(rows)==1788+len(Path('paper/pilot/controls.jsonl').read_text().splitlines())
        rows.extend(c for x in map(json.loads,Path('phase2/bench/checks.jsonl').open()) for c in x['claims'] if x['ok'])
else:
    rows=[r for d in sys.argv[1:] for r in map(json.loads,Path('dataset',d,'claims.jsonl').open())]
src='import Lean\nopen Lean Elab Command\n'
if mathlib:
    src=src.replace('import Lean','import Mathlib')
    for f in sorted(Path('phase3').glob('b00[123]/solver/*.json')):
        if f.parent.parent.name>batch:continue
        x=json.loads(f.read_text())
        rows.append(dict(id='mathlib/'+x['id'],target=x['code'].split('theorem claim : '+('¬ ' if x['verdict']=='BROKEN' else ''),1)[1].split(' := by')[0]))
for label in ('b004','b005','b006','b007','b008','b009'):
    if not mathlib or label>batch:continue
    b=Path('phase3')/label
    added=[]
    for m in map(json.loads,(b/'manifest.jsonl').open()):
        d=b/m['shard']
        i=m['id']
        if (d/'corrected/solver'/f'{i}.json').exists(): d=d/'corrected'
        r=next(x for x in map(json.loads,(d/'prompts_checked.jsonl').open()) if x['id']==i)
        if label in ('b006','b007','b008','b009'):
            review=json.loads((d/'review'/f'{i}.json').read_text())
            if review['status']=='quarantine':continue
            assert review['status']=='pass' and r['ok']
        elif not r['ok']:continue
        header=r.get('preamble','').replace('import Mathlib','')
        if 'preamble' not in r and '.{u}' in r['target']:header+='universe u\n'
        added.append(dict(id=label+'/'+i,target=r['target'],header=header))
    assert len(added)==len({r['id'] for r in added})
    if label not in ('b006','b007','b008','b009'): assert len(added)==(97 if label=='b004' else 98)
    rows.extend(added)
for i,r in enumerate(rows):
    if 'header' in r:
        src+='section\n'+r['header']+f"\ndef prop{i} : Prop := ({r['target']})\nend\n"
        continue
    if 'Scheme.{' in r['target']:src+='section\nopen AlgebraicGeometry CategoryTheory CategoryTheory.Limits\nuniverse u\n'
    if 'SSet.' in r['target']:src+='section\nopen CategoryTheory\nopen scoped Simplicial\nuniverse u\n'
    src+=f"def prop{i} : Prop := ({r['target']})\n"
    if 'Scheme.{' in r['target'] or 'SSet.' in r['target']:src+='end\n'
src+='''
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashMap Expr Nat := {}
  for i in [:TOTAL] do
    let some (.defnInfo d) := env.find? (.mkSimple s!"prop{i}") | throwError "missing"
    let e := (d.value.instantiateLevelParams d.levelParams (d.levelParams.zipIdx.map fun p => Level.param (Name.mkSimple s!"level{p.2}"))).consumeMData
    if let some j := seen[e]? then
      IO.println s!"match {j} {i}"
    else
      seen := seen.insert e i
'''.replace('TOTAL',str(len(rows)))
with tempfile.TemporaryDirectory() as tmp:
    p=Path(tmp)/'Alpha.lean'
    p.write_text(src)
    result=subprocess.run(['lake','env','lean',p] if mathlib else ['lean','+v4.37.1',p],cwd=Path.home()/'ElenchusPilot' if mathlib else None,capture_output=True,text=True)
    if result.returncode:print([l for l in result.stdout.splitlines() if 'error' in l][:15]);raise SystemExit((result.stdout+result.stderr)[-800:])
    overlaps=[]
    for line in result.stdout.splitlines():
        if line.startswith('match '):
            pair=[rows[int(i)]['id'] for i in line.split()[1:]]
            print(*pair)
            overlaps.append(pair)
if sys.argv[1:]==['--release3']:
    import random,hashlib
    excluded={item.split('/')[1] for pair in overlaps for item in pair if item.startswith('control/')}
    controls=[r for r in map(json.loads,Path('paper/pilot/controls.jsonl').open()) if r['family'] not in excluded]
    random.Random(2027).shuffle(controls)
    report=dict(train_sha256=hashlib.sha256((root/'train.jsonl').read_bytes()).hexdigest(),
                comparisons='Lean 4.37.1 elaborated expression equality',matches=overlaps,
                excluded_families=sorted(excluded),remaining_controls=len(controls))
    (root/'overlap.json').write_text(json.dumps(report,indent=2)+'\n')
    (root/'control_prompts.jsonl').write_text(''.join(json.dumps(dict(target=r['target']),ensure_ascii=False)+'\n' for r in controls))

if phase2:
    Path(f'phase3/{batch}/overlap.json' if mathlib else 'phase2/bench/overlap.json').write_text(json.dumps(dict(total=len(rows),matches=overlaps))+'\n')
