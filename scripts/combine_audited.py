import json
from pathlib import Path
from collections import Counter
import argparse, hashlib, re
parser=argparse.ArgumentParser()
parser.add_argument('--batch3',action='store_true')
third=parser.parse_args().batch3
out=Path('dataset/release3' if third else 'dataset/release')
clusters={}
proofs={}
systems=set()
out.mkdir(exist_ok=True)
entries=[]
seen=set()
for batch in ['audited','audited2'] + (['audited3'] if third else []):
    def read(name):
        return map(json.loads,(Path('dataset')/batch/name).read_text().splitlines())
    for m,r in zip(read('train.manifest.jsonl'),read('train.jsonl'),strict=True):
        k=m['target_sha256'],m['angle']
        assert k not in seen and m['status']=='audit_pass'
        key,angle=k
        assert angle in range(1,6)
        identity=batch,m['domain'],m['id'],m['verdict']
        assert clusters.setdefault(key,identity)==identity
        messages=r['messages']
        assert [v['role'] for v in messages]==['system','user','assistant']
        assert all(isinstance(v['content'],str) and v['content'].strip() for v in messages)
        systems.add(messages[0]['content'])
        response=messages[-1]['content']
        if angle==1:
            target=' '.join(messages[1]['content'].split('\n',1)[1].split())
            assert hashlib.sha256(target.encode()).hexdigest()==key,identity
            assert response.startswith('[VERDICT] '+m['verdict']+'\n')
        if angle in (1,4):
            code,=re.findall(r'```lean4\n(.*?)\n```',response,re.S)
            assert proofs.setdefault(key,code)==code
        seen.add(k)
        entries.append((r,dict(m,row=len(entries)+1,batch=batch)))
assert all((key,a) in seen for key,_ in seen for a in [1,2,3,5])
assert len(systems)==1
for i,name in enumerate(['train.jsonl','manifest.jsonl']):
    (out/name).write_text(''.join(json.dumps(e[i],ensure_ascii=False)+'\n' for e in entries))
print(len(entries),Counter(a for _,a in seen),Counter(m['verdict'] for _,m in entries if m['angle']==1))
