import os,torch,json,random,textwrap,hashlib,sys
from pathlib import Path
from transformers import AutoTokenizer,AutoModelForCausalLM
from peft import LoraConfig,get_peft_model,set_peft_model_state_dict
from safetensors.torch import load_file
from verify import verify
os.chdir(Path(__file__).resolve().parent)
seed=int(sys.argv[1])
torch.manual_seed(seed)
path=Path.home()/'.cache/elenchus/kimina'
with open(path/'model.safetensors','rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()=='8eeb38242eec989e56aebbd23541f81ba770475556b7fd80038229959bf44e29'
import pickle,time
ext=json.load(open('external.data'))
test=json.load(open('../full/test.data'))
assert sum(json.load(open('../full/reference.scores')))==84
tok=AutoTokenizer.from_pretrained(path,padding_side='left')
base=AutoModelForCausalLM.from_pretrained(path,torch_dtype=torch.bfloat16).cuda()
model=get_peft_model(base,LoraConfig(r=8,lora_alpha=16,target_modules=['q_proj','v_proj'],task_type='CAUSAL_LM'))
model.print_trainable_parameters()
print(torch.cuda.get_device_name())
initial={k:v.detach().clone() for k,v in model.named_parameters() if v.requires_grad}
fence=chr(96)*3
def chat(user):
 return tok.apply_chat_template([dict(role='system',content='You are an expert in mathematics and Lean 4.'),dict(role='user',content=user)],tokenize=False,add_generation_prompt=True)
def prompt(r):
 stmt='import Mathlib\n\ntheorem claim : ('+r['goal']+') := by\n'
 if 'v' not in r:
  stmt='import Mathlib\nopen BigOperators Real Nat Topology Rat\ntheorem claim '+r['goal']+' := by\n'
  return chat('Complete the proof in Lean 4. Output only the proof code.\n'+stmt)+'[LEAN4_PROOF]\n'+fence+'lean4\n'+stmt+'  '
 return chat('Complete the proof in Lean 4. Output only the proof code.\n'+stmt)+'[LEAN4_PROOF]\n'+fence+'lean4\n'+stmt+'  intro'
def generate(rs,n):
 model.eval()
 b=tok([prompt(r) for r in rs],padding=True,return_tensors='pt',add_special_tokens=False).to('cuda')
 with torch.no_grad():
  ids=model.generate(**b,max_new_tokens=128,num_return_sequences=n,do_sample=n>1,temperature=.75 if n>1 else 1.,top_p=1.,top_k=0 if n>1 else 50,pad_token_id=151643,stop_strings=[fence],tokenizer=tok)
 return ids[:,b.input_ids.size(1):].tolist()
def cut(ids):
 for i,t in enumerate(ids):
  if t in (151645,151643) or fence in tok.decode(ids[max(0,i-2):i+1]):return ids[:i+1]
 return ids
def roll(rs,n,name):
 rows=[];seq=[]
 for i in range(0,len(rs),8//n):
  batch=rs[i:i+8//n]
  for j,y in enumerate(generate(batch,n)):
   r=batch[j//n];y=cut(y)
   raw=tok.decode(y,skip_special_tokens=True).split(fence)[0]
   p=textwrap.dedent(('  intro' if 'v' in r else '  ')+raw).strip() if raw.strip() else ''
   rows.append((r['goal'],p));seq.append(y)
 json.dump(seq,open(name+'.tokens','w'))
 print(name,'nonempty',sum(bool(p) for q,p in rows))
 json.dump(rows,open(name+'.json','w'),ensure_ascii=False)
 return seq,verify(name)
def optimizer(lr):
 return torch.optim.AdamW([v for v in model.parameters() if v.requires_grad],lr=lr)
def step(opt):
 torch.nn.utils.clip_grad_norm_(model.parameters(),1.)
 opt.step();opt.zero_grad()

def schedule(arm):
 path=Path('../full/packed.pkl')
 assert hashlib.sha256(path.read_bytes()).hexdigest()=='eca9e573682eb0707b6e7e59fd601c497ec342b811e59b9fca333c004e68a4ad'
 data=pickle.load(open(path,'rb'))
 budget=sum(len(y) for x,y,a in data)
 pool=[(x,y) for x,y,a in data if arm=='multi' or a==1]
 rng=random.Random(seed)
 selected=[]
 left=budget
 while left:
  rng.shuffle(pool)
  for x,y in pool:
   selected.append((x,y[:left]))
   left-=len(selected[-1][1])
   if not left:break
 rng.shuffle(selected)
 steps=[];rows=[];left=1024
 for x,y in selected:
  while y:
   z=y[:left];rows.append((x,z));left-=len(z)
   x=x+z;y=y[len(z):]
   if not left:steps.append(rows);rows=[];left=1024
 if rows:steps.append(rows)
 info=dict(arm=arm,seed=seed,steps=len(steps),supervised=sum(len(y) for b in steps for x,y in b),context=sum(len(x) for b in steps for x,y in b))
 assert info['supervised']==budget
 print(info)
 json.dump(info,open(f'{arm}{seed}.budget','w'))
 return steps

def fit(arm,name):
 for k,v in model.named_parameters():
  if k in initial:v.data.copy_(initial[k])
 steps=schedule(arm)
 opt=optimizer(.0001)
 model.train()
 model.gradient_checkpointing_enable(gradient_checkpointing_kwargs={'use_reentrant':False})
 ck=Path(name+'.pt')
 start=0
 if ck.exists():
  state=torch.load(ck,map_location='cpu',weights_only=True)
  for k,v in model.named_parameters():
   if k in initial:v.data.copy_(state['params'][k])
  opt.load_state_dict(state['opt']);start=state['next']
 now=time.time()
 for j in range(start,len(steps)):
  rows=sorted(steps[j],key=lambda z:sum(map(len,z)))
  total=sum(len(y) for x,y in rows)
  while rows:
   w=sum(map(len,rows[-1]))
   size=max(1,min(6,640//w))
   b=rows[-size:];del rows[-size:]
   inp=torch.tensor([[151643]*(w-len(x+y))+x+y for x,y in b],device='cuda')
   mask=torch.tensor([[0]*(w-len(x+y))+[1]*len(x+y) for x,y in b],device='cuda')
   n=max(len(y) for x,y in b)
   labels=torch.tensor([[-100]*(n-len(y))+y for x,y in b],device='cuda')
   logits=model(inp,attention_mask=mask,use_cache=False,logits_to_keep=n+1).logits[:,:-1].float()
   loss=torch.nn.functional.cross_entropy(logits.reshape(-1,logits.size(-1)),labels.flatten(),reduction='sum')/total
   loss.backward()
   del logits,loss
  torch.nn.utils.clip_grad_norm_(model.parameters(),1.,error_if_nonfinite=True)
  opt.step();opt.zero_grad()
  if j==start or (j+1)%10==0:print(name,j+1,len(steps),round(time.time()-now,1))
  if (j+1)%50==0 or j+1==len(steps):
   torch.save(dict(params={k:v.detach() for k,v in model.named_parameters() if k in initial},opt=opt.state_dict(),next=j+1),name+'.tmp')
   os.replace(name+'.tmp',ck)
 model.gradient_checkpointing_disable()
 model.save_pretrained(name)
for arm in sys.argv[2:]:
 name=arm if arm=='base' else arm+str(seed)
 if arm!='base' and not Path(name+'_dev.scores').exists():fit(arm,name)
 elif arm!='base':set_peft_model_state_dict(model,load_file(name+'/adapter_model.safetensors'))
 for tag,items in [('_dev',test),('_ext',ext)]:
  if not Path(name+tag+'.scores').exists():roll(items,1,name+tag)
