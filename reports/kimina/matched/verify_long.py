import subprocess,os,json,re,sys
def verify(name):
 rows=json.load(open(name+'.json'))
 ext=name.endswith('_ext')
 code='import Mathlib\nset_option maxHeartbeats 60000\n'
 if ext:code+='open BigOperators Real Nat Topology Rat\n'
 ranges={}
 for i,(q,p) in enumerate(rows):
  if not p.strip() or re.search(r'(?i)\b(sorry|admit|axiom|unsafe|native_decide|run_tac|elab|macro|theorem|def|example|instance|set_option|import|initialize|eval|namespace|end|open|syntax|command|by_elab|partial|opaque|attribute|local)\b|#|/-|\x60|proofTest',p):continue
  start=code.count('\n')+1
  header=q if ext else ': ('+q+')'
  code+=f'theorem proofTest{i} {header} := by\n  '+p.strip().replace('\n','\n  ')+f'\n#print axioms proofTest{i}\n'
  ranges[i]=range(start,code.count('\n')+1)
 proc=subprocess.run(['bwrap','--ro-bind','/','/','--unshare-net','--tmpfs','/tmp','--proc','/proc','--dev','/dev','lean','-DmaxErrors=100000','--stdin'],cwd=os.path.expanduser('~/ElenchusPilot'),input=code,capture_output=True,text=True,timeout=480,env=dict(os.environ,LEAN_PATH=open('lean-path.txt').read().strip()))
 log=proc.stdout+proc.stderr
 open(name+'.diagnostic','w').write(log) if 'maximum number of errors' in log else None
 assert 'maximum number of errors' not in log
 open(name+'.lean.log','w').write(log)
 assert (not ranges or 'proofTest' in log) and proc.returncode in (0,1),log[:200]
 errs=set(map(int,re.findall(r':(\d+):\d+: error',log)))
 good=[0]*len(rows)
 for i,rr in ranges.items():
  m=re.search(f"'proofTest{i}' (.*)",log)
  if m and not errs.intersection(rr) and (m[1]=='does not depend on any axioms' or re.fullmatch(r'depends on axioms: \[(propext|Classical\.choice|Quot\.sound|, )+\]',m[1])):good[i]=1
 json.dump(good,open(name+'.scores','w'))
 print(name,sum(good),len(rows),flush=True)
 return good
if __name__=='__main__':
 for name in sys.argv[1:]:verify(name)
