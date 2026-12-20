"""Verify completed Flash shards individually, then assemble review-only conversations."""
import hashlib, json, re, subprocess, sys, tempfile
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
batch3 = '--batch3' in sys.argv
if batch3: sys.argv.remove('--batch3')
batch2 = '--batch2' in sys.argv
if batch2: sys.argv.remove('--batch2')
out=Path('dataset/review3' if batch3 else 'dataset/review2' if batch2 else 'dataset/review')
out.mkdir(parents=True,exist_ok=True)
system='Decide the mathematical claim or explain the supplied argument. Use Lean 4 when a certificate is requested. Natural-number subtraction stops at zero.'
forbidden=re.compile(r'\b(sorry|admit|axiom|unsafe|implemented_by|extern|native_decide|run_tac|run_cmd|elab|macro|theorem|example|instance|import|set_option|initialize|opaque|def|syntax)\b|#(?:eval|check|print)|```')
def lean(code):
    with tempfile.TemporaryDirectory() as d:
        Path(d,'Verify.lean').write_text(code+'\n#print axioms certificate\n')
        return subprocess.run(['lean','+v4.37.1','-j1','Verify.lean'],cwd=d,capture_output=True,text=True,timeout=25)
def verify(r):
    try:
        target=r['target'].strip()
        proof=r['proof'].strip()
        assert r['verdict'] in ('BROKEN','PROVEN')
        assert target and proof and not forbidden.search(target+' '+proof)
        assert all(isinstance(r[k],str) and r[k].strip() for k in ('reasoning','method','autopsy','intuition'))
        goal=target if r['verdict']=='PROVEN' else '¬ ('+target+')'
        prefix='theorem certificate : ('+goal+') := '
        code=prefix+proof
        p=lean(code)
        if p.returncode: return dict(r,rejection=(p.stdout+p.stderr)[:800])
        ax=next(x for x in p.stdout.splitlines() if x.startswith("'certificate'"))
        assert ax=="'certificate' does not depend on any axioms" or (ax.startswith("'certificate' depends on axioms: [") and set(ax.split('[')[1].rstrip(']').split(', ')) <= {'propext','Classical.choice','Quot.sound'})
        block='```lean4\n'+code+'\n```'
        views={1:('Decide this Lean 4 claim and give a certificate.\n'+target,'[VERDICT] '+r['verdict']+'\n[REASONING] '+r['reasoning']+'\n[LEAN4_PROOF]\n'+block),
               2:('Explain how to approach this claim and why the method works.\n'+target,r['method']),
               3:('Explain the role of the assumptions or the boundary of validity.\n'+target,r['autopsy']),
               5:(code,r['intuition'])}
        if all(r.get(k) for k in ('buggy_proof','error','fix')) and not forbidden.search(r['buggy_proof']):
            buggy=prefix+r['buggy_proof']
            err=lean(buggy)
            if err.returncode and 'error:' in err.stdout and 'timeout' not in err.stdout:
                views[4]=('Repair this Lean proof.\n'+buggy+'\n'+err.stdout+err.stderr,r['fix']+'\n'+block)
        return dict(r,views=views,axioms=ax,code=code)
    except Exception as exc:
        return dict(r,rejection=repr(exc))
def write(path,rows):
    temp=path.with_suffix('.tmp')
    temp.write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows))
    temp.replace(path)
for domain in sys.argv[1:]:
    assert re.fullmatch('[a-z_]+',domain)
    raw=(Path('dataset')/domain/'claims.jsonl').read_text()
    jobs=[dict(json.loads(line),domain=domain) for line in raw.splitlines() if line.strip()]
    with ThreadPoolExecutor(4) as pool:
        results=list(pool.map(verify,jobs))
    write(out/(domain+'.checked.jsonl'),results)
    print(domain,len(results),sum('rejection' in r for r in results),'rejected')
seen=set()
if batch2 or batch3:
    for r in map(json.loads,Path('dataset/release/manifest.jsonl' if batch3 else 'dataset/audited/train.manifest.jsonl').read_text().splitlines()):
        seen.add(r['target_sha256'])
for r in map(json.loads,Path('dataset/combined/train.jsonl').read_text().splitlines()):
    if '[VERDICT]' in r['messages'][2]['content']:
        seen.add(' '.join(r['messages'][1]['content'].splitlines()[-1].split()))
rows=[]
manifest=[]
for file in sorted(out.glob('*.checked.jsonl')):
    for r in map(json.loads,file.read_text().splitlines()):
        if batch3 and r.get("duplicate_of"): continue
        if batch2 and r["domain"]=="algebra" and r["id"] in {"algebra039","algebra097"}: continue
        key=' '.join(r['target'].split())
        if 'rejection' in r or key in seen or hashlib.sha256(key.encode()).hexdigest() in seen: continue
        seen.add(key)
        for angle,(q,a) in r['views'].items():
            rows.append(dict(messages=[dict(role=role,content=text) for role,text in zip(('system','user','assistant'),(system,q,a))]))
            manifest.append(dict(family=r.get('family'),row=len(rows),domain=r['domain'],id=r['id'],angle=int(angle),verdict=r['verdict'],target_sha256=hashlib.sha256(key.encode()).hexdigest(),status='pending_semantic_review'))
if rows:
    write(out/'views.jsonl',rows)
    write(out/'manifest.jsonl',manifest)
print(Counter(m['angle'] for m in manifest))
