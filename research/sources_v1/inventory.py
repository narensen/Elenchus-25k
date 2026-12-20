import json,tarfile,re,gzip
from pathlib import Path
revs=dict(l.split() for l in Path('revisions.txt').read_text().splitlines())
prior={json.loads(l)['path'] for l in gzip.open('../index/modules.jsonl.gz')}
groups={}
with open('modules.jsonl','w') as out:
 for k,rev in revs.items():
  paths=set()
  with tarfile.open(k+'.tar.gz') as tf:
   for f in tf:
    if not f.isfile() or not f.name.endswith('.lean'):continue
    paths.add(f.name)
    m=re.fullmatch(r'(?:problems/(\d+)/Erdos\d+|FormalConjectures/ErdosProblems/(\d+))\.lean',f.name)
    family='erdos/'+(m[1] or m[2]) if m else None
    if family:groups.setdefault(family,set()).add(k)
    print(json.dumps(dict(source=k,revision=rev,path=f.name,family_hint=family,status='quarantined')),file=out)
  print(k,len(paths),'previous paths',len(paths&prior))
print('Erdos IDs',sum('erdos-lean' in x for x in groups.values()),'shared',sum(len(x)>1 for x in groups.values()))
