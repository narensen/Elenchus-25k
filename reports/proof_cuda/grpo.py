import torch,json,re,random,os,subprocess,pathlib,collections
from transformers import AutoModelForCausalLM,AutoTokenizer
from peft import LoraConfig,get_peft_model
D=pathlib.Path(__file__).resolve().parent
os.chdir(D)
torch.manual_seed(42)
path='/tmp/elen-qwen'
tok=AutoTokenizer.from_pretrained(path,padding_side='left')
base=AutoModelForCausalLM.from_pretrained(path,torch_dtype=torch.bfloat16).cuda()
model=get_peft_model(base,LoraConfig(r=8,lora_alpha=16,target_modules=['q_proj','v_proj'],task_type='CAUSAL_LM'))
data=collections.defaultdict(dict)
root=D.parents[1]/'dataset/release4_checked'
for l,t in zip(open(root/'train.jsonl'),open(root/'train.manifest.jsonl'),strict=True):
 t=json.loads(t)
 if t['verdict']!='PROVEN' or t['domain'] in ('integers','lists','orders'):continue
 m=json.loads(l)['messages'];a=t['angle'];r=data[t['target_sha256']]
 if a==1:r[0]=m[1]['content'].split('\n',1)[-1]
 r[a]=m[2]['content']
test=json.load(open('../qwen_pilot/grid.json'))[128:]
train=[]
for r in data.values():
 q=r[0]
 if len(q)>130 or '\n' in q or ':= by' not in r[1]:continue
 proof=r[1].split(':= by',1)[1].split(chr(96)*3)[0].strip()
 if not proof or len(tok.encode(proof))>60:continue
 train.append((q,proof,r))
random.Random(42).shuffle(train)
train=train[:256]
assert not set(q for q,p,r in train)&set(q for d,q,t in test)
print('train',len(train),flush=True)
def prompt(q):return 'import Mathlib\n\ntheorem claim : ('+q+') := by\n '
def gen(qs,n=1):
 model.eval()
 batch=tok([prompt(q) for q in qs],padding=True,return_tensors='pt').to('cuda')
 with torch.no_grad():
  ids=model.generate(**batch,max_new_tokens=56,do_sample=n>1,num_return_sequences=n,pad_token_id=tok.eos_token_id,**(dict(temperature=.8,top_k=0,top_p=1.) if n>1 else {}))
 return tok.batch_decode(ids[:,batch.input_ids.size(1):],skip_special_tokens=True)
def evaluate(name):
 ans=[]
 for j in range(0,len(test),12):ans+=gen([q for d,q,t in test[j:j+12]])
 json.dump([(q,p) for (d,q,t),p in zip(test,ans)],open(name+'.json','w'))
 print(name,ans[:2],flush=True)
from verify import verify
from peft import set_peft_model_state_dict
from safetensors.torch import load_file
set_peft_model_state_dict(model,load_file('multi/adapter_model.safetensors'))
opt=torch.optim.AdamW([v for v in model.parameters() if v.requires_grad],lr=.00004)
def logp(x,y):
 inp=torch.tensor([x+y],device='cuda')
 logits=model(inp,use_cache=False,logits_to_keep=len(y)+1).logits[0,:-1].float()
 return -torch.nn.functional.cross_entropy(logits,inp[0,-len(y):],reduction='none')
for rnd in range(2):
 qs=[q for q,p,r in train if len(tok.encode(p))<24][rnd*16:rnd*16+16]
 rows=[]
 for j in range(0,len(qs),4):
  ps=gen(qs[j:j+4],4)
  rows.extend((qs[j+i//4],p) for i,p in enumerate(ps))
 name='samples'+str(rnd)
 json.dump(rows,open(name+'.json','w'))
 scores=verify(name)
 mixed=0
 opt.zero_grad()
 for j,q in enumerate(qs):
  s=torch.tensor(scores[j*4:j*4+4],device='cuda',dtype=torch.float)
  if not 0<s.sum()<4:continue
  mixed+=1
  adv=(s-s.mean())/s.std()
  for k,a in enumerate(adv):
   y=tok.encode(rows[4*j+k][1])
   if len(y)<56:y.append(tok.eos_token_id)
   lp=logp(tok.encode(prompt(q)),y)
   ratio=(lp-lp.detach()).exp()
   (-torch.minimum(ratio*a,ratio.clamp(.8,1.2)*a).mean()/4).backward()
 print('mixed',mixed,flush=True)
 if mixed:
  torch.nn.utils.clip_grad_norm_(model.parameters(),1)
  opt.step()
model.save_pretrained('grpo')
evaluate('grpo')
verify('grpo')
