import json,sys,pathlib
from math_verify import parse,verify,LatexExtractionConfig
arm=sys.argv[1]
rows={r['unique_id']:r['answer'] for r in map(json.loads,open('test.jsonl'))}
outputs=[r for f in sorted(pathlib.Path(arm).glob('*.json')) for r in json.load(open(f))]
assert len(outputs)==500 and set(r['id'] for r in outputs)==set(rows)
def boxed(s):
 start=s.rfind('\\boxed{')
 if start<0:return ''
 depth=1
 for i in range(start+7,len(s)):
  depth+=(s[i]=='{')-(s[i]=='}')
  if depth==0:return s[start+7:i]
 return ''
def norm(x):return parse('$'+x+'$',extraction_config=[LatexExtractionConfig()],fallback_mode='no_fallback')
for r in outputs:
 ans=boxed(r['text']);gold=rows[r['id']]
 r['answer']=ans
 r['correct']=bool(ans and (ans.strip()==gold.strip() or verify(norm(gold),norm(ans))))
json.dump(outputs,open(arm+'.scored.json','w'))
print(arm,'accepted',sum(x['correct'] for x in outputs),'missing box',sum(not x['answer'] for x in outputs),'capped',sum(x['capped'] for x in outputs))
