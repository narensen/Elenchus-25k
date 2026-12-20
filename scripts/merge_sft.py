import json
from pathlib import Path
out=Path('dataset/combined')
out.mkdir(exist_ok=True)
seen=set()
skip=set()
entries=[]
for batch in ('v0','flash_order'):
    root=Path('dataset')/batch
    def read(name):
        return map(json.loads,(root/(name+'.jsonl')).read_text().splitlines())
    for row,m in zip(read('train'),read('manifest'),strict=True):
        key=(m['draft'],m['verdict'])
        if m['angle']==1:
            binder,body=row['messages'][1]['content'].splitlines()[-1].split(', ')
            *hs,c=body.split(' → ')
            statement=(binder,tuple(sorted(hs)),c)
            if statement in seen: skip.add(key)
            seen.add(statement)
        if key not in skip:
            entries.append((row,dict(m,row=len(entries)+1,batch=batch)))
assert len({r['messages'][1]['content'] for r,m in entries})==len(entries)
for i,name in enumerate(['train','manifest']):
    (out/(name+'.jsonl')).write_text(''.join(json.dumps(e[i],ensure_ascii=False)+'\n' for e in entries))
(out/'axioms.log').write_text(''.join((Path('dataset')/b/'axioms.log').read_text() for b in ('v0','flash_order')))
print(len(entries),len(seen))
