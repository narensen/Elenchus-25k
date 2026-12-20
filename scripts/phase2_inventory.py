from pathlib import Path
import json,gzip,hashlib,subprocess,collections,re
out=Path('phase2/mathlib')
lib=Path.home()/'ElenchusPilot/.lake/packages/mathlib'
rev=subprocess.check_output(['git','rev-parse','HEAD'],cwd=lib,text=True).strip()
assert rev=='58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf'
def read(f):return map(json.loads,gzip.open('data/'+f+'.jsonl.gz','rt'))
def norm(s):return ' '.join(s.split())
def sha(s):return hashlib.sha256(s.encode()).hexdigest()
def write(f,rows):
 with (out/f).open('w') as file:
  for r in rows:print(json.dumps(r,ensure_ascii=False),file=file)
sources={x['id']:x for x in read('day1')}
# Connected components across file, declaration spelling and draft collisions.
parents={}
def root(x):
 parents.setdefault(x,x)
 while parents[x]!=x:
  parents[x]=parents[parents[x]];x=parents[x]
 return x
def link(a,b):
 a,b=root(a),root(b)
 parents[max(a,b)]=min(a,b)
for x in sources.values():link(x['path'],'sig:'+sha(norm(x['signature'])))
for r in read('expanded'):link(sources[r['source_id']]['path'],'target:'+sha(norm(r['target_fragment'])))
def family(x):return sha(root(x['path']))
def split(x):
 n=int(family(x)[:8],16)%10
 return 'eval' if n==0 else 'grpo' if n==1 else 'sft'
write('registry.jsonl',(dict(source_id=k,path=x['path'],family=family(x),split=split(x)) for k,x in sources.items()))
print(collections.Counter(map(split,sources.values())))
pool=collections.defaultdict(list);files={}
for r in read('expanded'):
 x=sources[r['source_id']];path=x['path'];d=path.split('/')[1]
 if d in ("Tactic","Testing","Basic") or r["tier"]!='multiple' or split(x)!='sft' or not 90<=len(x['signature'])<=500:continue
 if path not in files:files[path]=norm((lib/path).read_text()) if (lib/path).exists() else ''
 sig=norm(x['signature'])
 if files[path].count(sig)!=1 or not re.fullmatch(r"[a-zA-Z_][\w']*",x['local_name']):continue
 if norm(r['target_fragment']) not in norm(sig.replace('('+r['drop'][0]+' : '+r['drop'][1]+')','')):continue
 pool[d].append(dict(**{**r,'split':'sft'},domain=d,family=family(x),source=x,installed_revision=rev,toolchain='leanprover/lean4:v4.37.1',worker='local_elaboration',path_out='phase2/mathlib/elaboration.jsonl'))
for a in pool.values():a.sort(key=lambda x:sha(x['id']))
seen=set();rows=[]
while len(rows)<750:
 before=len(rows)
 for d in sorted(pool):
  while pool[d]:
   x=pool[d].pop()
   if x['family'] in seen:continue
   seen.add(x['family']);rows.append(x);break
  if len(rows)==750:break
 if before==len(rows):break
print(len(rows),collections.Counter(x['domain'] for x in rows))
assert len(rows)==750
write('candidates.jsonl',rows)
with (out/'reserve.tsv').open('w') as f:
 for r in rows:
  x=r['source']
  print(r['id'],x['path'][:-5].replace('/','.')+':'+x['local_name'],r['drop'][0],sep='\t',file=f)
