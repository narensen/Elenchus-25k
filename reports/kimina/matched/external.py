import re,json,pathlib
from replay import run
prefix='import Mathlib\nopen BigOperators Real Nat Topology Rat\n'
rows=[]
for f in sorted(pathlib.Path('Valid').glob('*.lean')):
 s=re.sub(r'--.*','',f.read_text()).split('theorem '+f.stem,1)
 if len(s)!=2 or ':= by' not in s[1]:continue
 header=' '.join(s[1].rsplit(':= by',1)[0].split())
 assert not re.search(r'sorry|--|/-|\btheorem\b',header),f
 rows.append(dict(id=f.stem,goal=header))
code=prefix+''.join(f"theorem target{i} {r['goal']} := by sorry\n" for i,r in enumerate(rows))
p=run(code)
open('elaboration.log','w').write(p.stdout+p.stderr)
bad={int(x)-3 for x in re.findall(r'<stdin>:(\d+):\d+: error',p.stdout)}
assert p.returncode==0 or bad
valid=[r for i,r in enumerate(rows) if i not in bad]
print(len(rows),len(valid))
json.dump(valid,open('external.data','w'),ensure_ascii=False)
