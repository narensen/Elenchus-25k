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
evaluate('base')
initial={k:v.detach().clone() for k,v in model.named_parameters() if v.requires_grad}
def step(loss,opt):
 opt.zero_grad();loss.backward();torch.nn.utils.clip_grad_norm_(model.parameters(),1);opt.step()
for name in ['proof','multi']:
 for k,v in model.named_parameters():
  if k in initial:v.data.copy_(initial[k])
 opt=torch.optim.AdamW([v for v in model.parameters() if v.requires_grad],lr=.0004)
 model.train()
 for epoch in range(2):
  samples=[]
  for i,(q,p,r) in enumerate(train):
   samples.append((prompt(q),' '+p))
   a=[2,3,5,6][(i+epoch)%4]
   samples.append((prompt(q),' '+p) if name=='proof' else (q+'\n'+{2:'Method',3:'Hypotheses',5:'Intuition',6:'Solution'}[a]+':',' '+r[a]))
  random.Random(epoch).shuffle(samples)
  for j in range(0,len(samples),8):
   pairs=[(tok.encode(x),tok.encode(y)[:80]+[tok.eos_token_id]) for x,y in samples[j:j+8]]
   width=max(len(x+y) for x,y in pairs)
   inp=torch.tensor([x+y+[tok.eos_token_id]*(width-len(x+y)) for x,y in pairs],device='cuda')
   lab=torch.tensor([[-100]*len(x)+y+[-100]*(width-len(x+y)) for x,y in pairs],device='cuda')
   loss=model(inp,labels=lab,use_cache=False).loss
   step(loss,opt)
  print(name,epoch,float(loss.detach()),flush=True)
 model.save_pretrained(name)
 evaluate(name)
json.dump([q for q,p,r in train],open('train.json','w'))
