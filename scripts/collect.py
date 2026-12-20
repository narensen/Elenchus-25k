"""Index likely hypothesis-bearing declarations. No Lean elaboration or labels."""
import gzip, hashlib, json, re, sys
from pathlib import Path
from collections import Counter

rev = '3b556f815b813d7d43e156c4ffc2c07abb413ce0'
root = Path(sys.argv[1])
assert root.name == 'mathlib4-' + rev
decl = re.compile(r'^(?:@\[[^\n]*?\]\s+)?(?:(?:protected|nonrec) )?(?:theorem|lemma)\s+([^\s:({\[]+)', re.M)
binder = re.compile(r'\(\s*(h[\w\'₀-₉]*)(?:\s+h[\w\'₀-₉]*)*\s*:')
counts = Counter()
with gzip.open('data/seeds.jsonl.gz','wt',encoding='utf8') as out:
    for file in sorted((root/'Mathlib').rglob('*.lean')):
        src = file.read_text()
        path = file.relative_to(root).as_posix()
        for m in decl.finditer(src):
            head = src[m.start():m.start()+2400].partition(':=')
            if not head[1] or re.search(r'\n\S|/-|--|\bwhere\b',head[0]): continue
            signature = head[0].rstrip()
            hints = []
            for b in binder.finditer(signature):
                depth = 1
                for i in range(b.end(),len(signature)):
                    depth += (signature[i]=='(') - (signature[i]==')')
                    if depth == 0:
                        hints.append(signature[b.start():i+1])
                        break
            if len(hints)<2: continue
            line = src.count('\n',0,m.start())+1
            uid = hashlib.sha256(f'{rev}:{path}:{line}'.encode()).hexdigest()[:24]
            row = dict(id=uid,revision=rev,path=path,line=line,local_name=m[1],
                       signature=signature,binder_candidates=hints,status='unverified')
            print(json.dumps(row,ensure_ascii=False),file=out)
            counts[path.split('/')[1]]+=1
print(sum(counts.values()),counts.most_common(8))
