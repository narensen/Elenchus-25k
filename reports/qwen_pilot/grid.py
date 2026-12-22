import json,random,subprocess,os,re,pathlib
out=pathlib.Path(__file__).parent
data=[]
for l,t in zip(open('dataset/release4_checked/train.jsonl'),open('dataset/release4_checked/train.manifest.jsonl'),strict=True):
 t=json.loads(t)
 if t['angle']!=1 or t['verdict']!='PROVEN': continue
 q=json.loads(l)['messages'][1]['content'].split('\n',1)[-1]
 if len(q)<120 and '\n' not in q and '#' not in q and 'theorem' not in q:data.append((t['domain'],q))
random.Random(42).shuffle(data)
data=[x for x in data if x[0] not in ('integers','lists','orders')][:128]+[x for x in data if x[0] in ('integers','lists','orders')][:48]
print(len(data),flush=True)
tactics=['omega','simp','grind','aesop','decide','ring']
rows=[]
for j in range(0,len(data),32):
 code='import Mathlib\nset_option maxHeartbeats 60000\n'
 for i,(d,q) in enumerate(data[j:j+32]):
  for k,a in enumerate(tactics):
   code+=f'theorem test{i}x{k} : ({q}) := by {a}\n#print axioms test{i}x{k}\n'
 p=subprocess.run(['bwrap','--ro-bind','/','/','--unshare-net','--tmpfs','/tmp','--proc','/proc','--dev','/dev','lean','--stdin'],cwd=os.path.expanduser('~/ElenchusPilot'),input=code,capture_output=True,text=True,timeout=180,env=dict(os.environ,LEAN_PATH=open('/tmp/elen-grpo-path').read().strip()))
 assert 'test0x0' in p.stdout,(p.stderr,p.stdout[:200])
 for i,(d,q) in enumerate(data[j:j+32]):
  good=[]
  for k in range(len(tactics)):
   m=re.search(f"'test{i}x{k}' (.*)",p.stdout)
   good.append(int(bool(m and (m[1]=='does not depend on any axioms' or re.fullmatch(r'depends on axioms: \[(propext|Classical.choice|Quot.sound|, )+\]',m[1])))))
  rows.append([d,q,good])
 (out/'grid.json').write_text(json.dumps(rows,ensure_ascii=False))
 print(len(rows),sum(any(x[2]) for x in rows),flush=True)
