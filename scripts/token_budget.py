# /// script
# dependencies = ["tokenizers==1.0.0"]
# ///
"""uv run scripts/token_budget.py OUTPUT_DIR [additional verified export dirs ...]"""
import sys,json,hashlib,statistics,math,urllib.request
from pathlib import Path
from tokenizers import Tokenizer
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
path=Path.home()/'.cache/elenchus/inkling.json'
if not path.exists():
 path.parent.mkdir(parents=True,exist_ok=True)
 urllib.request.urlretrieve('https://huggingface.co/thinkingmachines/Inkling-2-Mini-Base/resolve/main/tokenizer.json',path)
assert sha(path)=='7f332727f9a3f093dd452a39cc978e6757627e5dad1b0673aa4e75174f236dd6'
tok=Tokenizer.from_file(str(path)).compile()
out=Path(sys.argv[1])
claims={};targets=set();inputs={};batches={}
def summarize(rs):
 totals=sorted(c['total'] for c in rs)
 n=len(totals);total=sum(totals)
 return dict(claims=n,rows=sum(len(c['angles']) for c in rs),tokens=total,assistant=sum(c['assistant'] for c in rs),mean=round(total/n,2),median=statistics.median(totals),min=min(totals),max=max(totals),at_least_4000=sum(t>=4000 for t in totals),gap=4000*n-total)
for root in map(Path,['dataset/release4_checked','phase3/b001','phase3/b002',*sys.argv[2:]]):
 f=root/'train.jsonl';g=root/'train.manifest.jsonl'
 for p in (f,g):inputs[str(p)]=sha(p)
 batch={}
 for i,(l,m) in enumerate(zip(f.open(),g.open(),strict=True),1):
  r=json.loads(m);msgs=json.loads(l)['messages']
  assert r['row']==i and r.get('split','sft')=='sft' and r['status'] in ('audit_pass','reviewed_extension')
  key=r['domain'],r['id'];h=r['target_sha256']
  if key not in batch:
   assert key not in claims and h not in targets,key
   targets.add(h)
   claims[key]=batch[key]=dict(export=str(root),domain=key[0],id=key[1],target_sha256=h,angles={},total=0,assistant=0,prompt=0)
  c=batch[key];a=r['angle']
  assert h==c['target_sha256'] and a not in c['angles']
  assert [x['role'] for x in msgs]==['system','user','assistant']
  lengths=[len(tok.encode(x['content'],add_special_tokens=False).ids) for x in msgs]
  c['angles'][a]=sum(lengths)
  c['total']+=sum(lengths);c['assistant']+=lengths[-1];c['prompt']+=sum(lengths[:-1])
 assert all(1 in c['angles'] for c in batch.values())
 batches[str(root)]=summarize(batch.values())
for c in claims.values():c['below_reference']=c['total']<4000
s=summarize(claims.values())
s['required_remaining_mean']={n:math.ceil((4000*n-s['tokens'])/(n-len(claims))) for n in (20000,25000) if n>len(claims)}
out.mkdir(parents=True,exist_ok=False)
(out/'claims.jsonl').write_text(''.join(json.dumps(c)+'\n' for c in claims.values()))
(out/'summary.json').write_text(json.dumps(dict(content_only=True,tokenizer_sha256=sha(path),target_mean=4000,combined=s,batches=batches,inputs=inputs),indent=2)+'\n')
print(s)
