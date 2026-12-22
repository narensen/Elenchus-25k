from verify_long import verify
from replay import replay
import json,shutil
targets=[r['goal'] for r in json.load(open('../full/test.data'))]
for n in ('base','proof','multi','grpo','grind'):
 name='corrected_'+n+'_dev'
 shutil.copyfile('../full/'+n+'.json',name+'.json')
 rows=json.load(open(name+'.json'))
 assert [q for q,p in rows]==targets
 scores=verify(name)
 prev=json.load(open('../full/'+n+'.scores'))
 confirmed=[int(bool(v) and (bool(old) or replay(row))) for v,old,row in zip(scores,prev,rows)]
 json.dump(confirmed,open(name+'.confirmed','w'))
 print(n,sum(confirmed),flush=True)
