from pathlib import Path
import json,statistics
for split,n in [('dev',84),('ext',244)]:
 rows={}
 for p in sorted(Path('.').glob('*_'+split+'.scores')):
  s=json.loads(p.read_text())
  assert len(s)==n and set(s)<={0,1}
  rows[p.stem.split('_')[0]]=s
 print(split,{k:sum(v) for k,v in rows.items()})
 differences=[]
 for seed in ('42','73','109'):
  if not all(a+seed in rows for a in ('proof','multi')):continue
  x,y=[rows[a+seed] for a in ('proof','multi')]
  delta=sum(y)-sum(x)
  print(seed,'multi only',sum(b>a for a,b in zip(x,y)),'proof only',sum(a>b for a,b in zip(x,y)))
  differences.append(delta*100/n)
 if len(differences)==3:print('paired difference in percentage points, mean and sd',statistics.mean(differences),statistics.stdev(differences))
