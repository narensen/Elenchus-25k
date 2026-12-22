"""Freeze the checked Elenchus subset and measure supplementary supply without training."""
import collections
import json
import re
import subprocess
from select_pilot import base, root, work, lines, sha, Screen, protect, verify, Tokenizer, Path

verify()
for ledger in ['source','pools']:
    subprocess.run(['sha256sum','-c',f'inventory/{ledger}.sha256'],cwd=base,check=True)
tokfile=Path.home()/'.cache/elenchus/qwen-math/tokenizer.json'
assert sha(tokfile.read_bytes())==json.loads((work/'summary.json').read_text())['tokenizer_sha256']
tok=Tokenizer.from_file(str(tokfile))
def tokens(s):
    return len(tok.encode(s,add_special_tokens=False).ids)+1

out=work/'v2_context'
out.mkdir(exist_ok=True)
angles=collections.Counter()
seen=set()
rows=[]
for folder in ['dataset/release4_checked']+[f'phase3/b{i:03}' for i in range(1,10)]:
    d=root/folder
    manifest=d/'train.manifest.jsonl'
    if folder.startswith('phase'):
        hashes={line.split()[1]:line.split()[0] for line in open(d/'SHA256SUMS')}
        assert sha(manifest.read_bytes())==hashes[str(manifest.relative_to(root))]
    for n,(row,meta) in enumerate(zip(lines(d/'train.jsonl'),lines(manifest),strict=True),1):
        angle=meta['angle']
        if angle not in (2,3,4,6):
            continue
        key=(meta['target_sha256'],angle)
        assert key not in seen and n==meta['row']
        seen.add(key)
        size=tokens(row['messages'][-1]['content'])
        angles[angle]+=size
        rows.append(dict(source=folder,row=n,target=key[0],angle=angle,tokens=size,data=row))
assert len(rows)==7006 and len({r['target'] for r in rows})==2320 and sum(angles.values())==605171
def save(name,records):
    data=''.join(json.dumps(r,ensure_ascii=False,sort_keys=True)+'\n' for r in records).encode()
    file=out/name
    if file.exists():
        assert file.read_bytes()==data
    else:
        file.write_bytes(data)
    return sha(data)
digest=save('core.jsonl',rows)
screen=Screen()
protect(screen)
families=set()
contexts=set()
queue=[]
excluded=collections.Counter()
render={r['id']:r for r in lines(work/'render.jsonl')}
for src in ['book','gsm']:
    for r in lines(work/(src+'_pool.jsonl')):
        q,a=r['question'],r['solution']
        if src=='book':
            if render[r['id']]['errors'] or not render[r['id']]['count'] or re.search(r'\b(earlier|previous|above|this section|figure|example \d|as before)\b',q+' '+a,re.I):
                excluded['format_or_context']+=1
                continue
            family=r['id'].split('-')[0]
        else:
            family=';'.join(re.sub(r'[\d.]+','N',s.replace(' ','')) for s in re.findall(r'<<([^=]+)=',a))
            if (family,r['topic']) in contexts:
                excluded['same_pattern_and_topic']+=1
                continue
        if tokens(q)+tokens(a)>1451:
            excluded['length']+=1
            continue
        hit=screen.check(q)
        if hit:
            excluded[hit[0]]+=1
            continue
        families.add(family)
        contexts.add((family,r['topic']))
        screen.add(r['id'],q)
        queue.append(dict(id=r['id'],source=src,family=family,tokens=tokens(a),status='unscreened_math',pair_hash=sha(json.dumps([q,a],ensure_ascii=False).encode())))
info=dict(core_sha256=digest,core_angles=angles,core_rows=len(rows),targets=2320,
          inventory_sha256=save('supply.jsonl',queue),potential_rows=len(queue),family_groups=len(families),excluded=excluded,
          potential_tokens={s:sum(r['tokens'] for r in queue if r['source']==s) for s in ['book','gsm']},
          approved_supplement_tokens=0,training_started=False)
print(json.dumps(info,indent=2))
(out/'status.json').write_text(json.dumps(info,indent=2)+'\n')
