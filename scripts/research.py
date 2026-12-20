"""Build source indices from two extracted codeload archives. Requires PyYAML."""
import gzip, json, re, shutil, sys
from collections import Counter, defaultdict
from pathlib import Path
import yaml
F='c22ff4f30473e4e396a5c7acafea00fee4ae8fac'
E='791faabe620c9ef294e31eca0102e7dc3cbbac15'
base=Path(sys.argv[1])
fc=base/('formal-conjectures-'+F)
ep=base/('erdosproblems-'+E)
out=Path('research/index')
out.mkdir(exist_ok=True,parents=True)
for root,name in [(fc,'formal'),(ep,'erdos')]:
    shutil.copy(root/'LICENSE',out/('LICENSE.'+name))
shutil.copy(fc/'AUTHORS',out/'AUTHORS')
def save(name,rows):
    with gzip.GzipFile(out/(name+'.jsonl.gz'),'wb',mtime=0) as f:
        for r in rows:
            f.write((json.dumps(r,ensure_ascii=False)+'\n').encode())
db=yaml.safe_load((ep/'data/problems.yaml').read_text())
files={}
papers=defaultdict(list)
claims=[]
for file in sorted((fc/'FormalConjectures').rglob('*.lean')):
    path=file.relative_to(fc).as_posix()
    src=file.read_text()
    url=f'https://github.com/google-deepmind/formal-conjectures/blob/{F}/{path}'
    for key in sorted(set(re.findall(r'arxiv.org/(?:abs|pdf)/([0-9]{4}\.[0-9]{4,5})',src))):
        papers[key].append(path)
    files[path]=dict(path=path,url=url,lean_source=src)
    for m in re.finditer(r'^@\[category research (open|solved)\b([^\]]*)\]\s*(?:noncomputable )?(?:theorem|lemma|def)\s+([^\s:({\[]+)',src,re.M):
        line=src.count('\n',0,m.start())+1
        claims.append(dict(path=path,line=line,url=url+f'#L{line}',name=m[3],category=m[1],
            proof_links=re.findall(r'"(https?://[^"]+)"',m[2]) if 'formal_proof' in m[2] else []))
for row in db:
    n=row['number']
    path=f'FormalConjectures/ErdosProblems/{n}.lean'
    row.update(problem_url=f'https://www.erdosproblems.com/{n}',module=path if path in files else None,
               metadata_url=f'https://github.com/teorth/erdosproblems/blob/{E}/data/problems.yaml')
assert len(set(r['number'] for r in db))==len(db)
save('erdos',db)
save('modules',files.values())
save('claims',claims)
save('citations',[dict(id=k,url='https://arxiv.org/abs/'+k,modules=v) for k,v in sorted(papers.items())])
print(len(files),len(claims),Counter(c['category'] for c in claims),len(papers),len(db),sum(bool(r['module']) for r in db),Counter(r['status']['state'] for r in db))
