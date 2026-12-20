"""Build offline SFT leads and freeze whole evaluation families without opening their targets."""
import json, gzip, re, hashlib, subprocess
from pathlib import Path
from collections import defaultdict

base = Path('phase2/mathlib')
out = Path('phase2/collection_v2')
lib = Path.home()/'ElenchusPilot/.lake/packages/mathlib'
rev = subprocess.check_output(['git','rev-parse','HEAD'],cwd=lib,text=True).strip()
assert rev == '58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf'
def read(path):
    with (gzip.open(path,'rt') if path.suffix=='.gz' else path.open()) as f:
        yield from map(json.loads,f)
def norm(s):
    return ' '.join(s.split())
def write(name, text):
    p = out/name
    if p.exists():
        assert p.read_text()==text, 'Frozen file changed: '+name
    else:
        p.write_text(text)
def save(name,rows):
    write(name,''.join(json.dumps(x,ensure_ascii=False)+'\n' for x in rows))

registry = {x['source_id']:x for x in read(base/'registry.jsonl')}
used = {x['family'] for p in Path('phase3').glob('b00[1-8]/manifest.jsonl') for x in read(p)}
reserve = [x for x in registry.values() if x['split']=='eval']
assert not used.intersection(x['family'] for x in reserve)
save('reserved.jsonl',reserve)
sources = {x['id']:x for x in read(Path('data/day1.jsonl.gz')) if registry[x['id']]['split']=='sft' and registry[x['id']]['family'] not in used}
files = {}
pool = {}
for r in read(Path('data/expanded.jsonl.gz')):
    x = sources.get(r['source_id'])
    if not x or r['tier']!='multiple': continue
    path = x['path']
    if not re.fullmatch(r"[a-zA-Z_][\w']*",x['local_name']): continue
    if path not in files:
        files[path] = norm((lib/path).read_text()) if (lib/path).exists() else ''
    sig = norm(x['signature'])
    if files[path].count(sig)!=1 or norm(r['target_fragment']) not in norm(sig.replace('(%s : %s)'%tuple(r['drop']),'')): continue
    pool[r['id']] = dict(r,source=x,split='sft',family=registry[x['id']]['family'],domain=path.split('/')[1],installed_revision=rev,toolchain='leanprover/lean4:v4.37.1')
write('input.tsv',''.join(i+'\t'+r['source']['path'][:-5].replace('/','.')+':'+r['source']['local_name']+'\t'+r['drop'][0]+'\n' for i,r in pool.items()))
print(len(pool),'SFT leads',len(set(x['family'] for x in reserve)),'reserved families')

# Second invocation consumes the completed Lean scan. Never infer truth from usage.
if __name__ == '__main__':
    import sys
    if len(sys.argv)==1:
        sys.exit()
    from family_guard import check_training
    results = {}
    seen = set()
    for line in Path(sys.argv[1]).read_text().splitlines():
        if line.startswith('reject '):
            key = line.split()[1]
        else:
            entry = json.loads(line)
            key = entry['id']
            results[key] = entry
        assert key in pool and key not in seen
        seen.add(key)
    assert seen == pool.keys()
    by_domain = defaultdict(list)
    for key, lean in results.items():
        r = pool[key]
        by_domain[r['domain']].append(dict(r,lean=lean))
    # Prefer an unreferenced premise within a family; retain one lead per family.
    chosen = []
    seen_targets = set()
    for rows in by_domain.values():
        rows.sort(key=lambda x:(x['lean']['referenced'],hashlib.sha256(x['id'].encode()).hexdigest()),reverse=True)
    while any(by_domain.values()):
        for domain in sorted(by_domain):
            rows = by_domain[domain]
            if not rows: continue
            r = rows.pop()
            target = norm(r['lean']['target'])
            if r['family'] in used or target in seen_targets: continue
            chosen.append(r)
            used.add(r['family'])
            seen_targets.add(target)
    check_training(chosen)
    for flag, name in [(False,'preservation_leads'),(True,'referenced_leads')]:
        subset = [r for r in chosen if r['lean']['referenced']==flag]
        save(name+'.jsonl',subset)
        print(name,len(subset))

# Alternate proof controls. Never pass these through the deletion verifier.
directions = {}
tsv = []
for r in chosen:
    if not r['lean']['referenced'] or '↔' not in r['lean']['target']: continue
    src = r['source']
    side = 'mp' if int(r['family'][:8],16)%2 else 'mpr'
    key = src['id']+'-'+side
    directions[key] = dict(id=key,source_id=src['id'],source=src,domain=r['domain'],
        family=r['family'],split='sft',mutation_type='iff_direction',direction=side,
        status='unverified',installed_revision=rev,toolchain=r['toolchain'])
    tsv.append(key+'\t'+src['path'][:-5].replace('/','.')+':'+src['local_name']+'\t'+side+'\n')
write('directions.tsv',''.join(tsv))
if len(sys.argv)>2:
    controls = []
    for line in Path(sys.argv[2]).read_text().splitlines():
        if line.startswith('reject '):
            directions.pop(line.split()[1])
            continue
        lean = json.loads(line)
        r = directions.pop(lean['id'])
        if norm(lean['target']) in seen_targets: continue
        seen_targets.add(norm(lean['target']))
        controls.append(dict(r,lean=lean))
    assert not directions
    check_training(controls)
    save('direction_controls.jsonl',controls)
    print('direction controls',len(controls))
    # Controls replace their deletion siblings. This is a shortlist, not an assignment.
    positive = [r for r in chosen if not r['lean']['referenced']] + controls
    families = {r['family'] for r in positive}
    others = [r for r in chosen if r['family'] not in families]
    shortlist = [x for pair in zip(positive, others) for x in pair]
    assert len(shortlist)==len({r['family'] for r in shortlist})==2*len(positive)
    check_training(shortlist)
    save('shortlist.jsonl',shortlist)
