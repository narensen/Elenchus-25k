import json,subprocess,os,re,concurrent.futures,pathlib
def run(code):
 return subprocess.run(['bwrap','--ro-bind','/','/','--unshare-net','--tmpfs','/tmp','--proc','/proc','--dev','/dev','lean','--stdin'],cwd=os.path.expanduser('~/ElenchusPilot'),input=code,capture_output=True,text=True,timeout=120,env=dict(os.environ,LEAN_PATH=open('lean-path.txt').read().strip()))
def replay(item):
 q,p=item
 code=f'import Mathlib\nset_option maxHeartbeats 60000\ntheorem checkProof : ({q}) := by\n  '+p.strip().replace('\n','\n  ')+'\n#print axioms checkProof\n'
 r=run(code)
 return r.returncode==0 and bool(re.search(r"'checkProof' (does not depend on any axioms|depends on axioms: \[(propext|Classical\.choice|Quot\.sound|, )+\])",r.stdout))
if __name__=='__main__':
 data={}
 targets=[r['goal'] for r in json.load(open('../full/test.data'))]
 with concurrent.futures.ThreadPoolExecutor(2) as pool:
  for name in ['base','proof','multi','grpo']:
   rows=json.load(open('../full/'+name+'.json'))
   assert [q for q,p in rows]==targets
   checks=[tuple(row) for row,s in zip(rows,json.load(open('../full/'+name+'.scores')),strict=True) if s]
   fresh=[x for x in checks if x not in data]
   data.update(zip(fresh,pool.map(replay,fresh)))
   print(name,sum(data[x] for x in checks),len(checks),flush=True)
