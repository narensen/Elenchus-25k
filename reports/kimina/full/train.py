import os,torch,json,random,textwrap,hashlib,sys
from pathlib import Path
from transformers import AutoTokenizer,AutoModelForCausalLM
from peft import LoraConfig,get_peft_model,set_peft_model_state_dict
from safetensors.torch import load_file
from verify import verify
os.chdir(Path(__file__).resolve().parent)
torch.manual_seed(42)
path=Path.home()/'.cache/elenchus/kimina'
with open(path/'model.safetensors','rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()=='8eeb38242eec989e56aebbd23541f81ba770475556b7fd80038229959bf44e29'
import pickle,time
train=json.load(open('../train.data'))
test=json.load(open('test.data'))
assert sum(json.load(open('reference.scores')))==84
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
   p=textwrap.dedent('  intro'+raw).strip() if raw.strip() else ''
   rows.append((r['goal'],p));seq.append(y)
 json.dump(seq,open(name+'.tokens','w'))
 if not any(p for q,p in rows):raise RuntimeError('Empty generation')
 json.dump(rows,open(name+'.json','w'),ensure_ascii=False)
 return seq,verify(name)
def optimizer(lr):
 return torch.optim.AdamW([v for v in model.parameters() if v.requires_grad],lr=lr)
def step(opt):
 torch.nn.utils.clip_grad_norm_(model.parameters(),1.)
 opt.step();opt.zero_grad()
def sft(name):
 for k,v in model.named_parameters():
  if k in initial:v.data.copy_(initial[k])
 samples=[(x,y) for x,y,a in pickle.load(open('packed.pkl','rb')) if name=='multi' or a==1]
 samples.sort(key=lambda z:len(z[0])+len(z[1]))
 batches=[]
 while samples:
  w=sum(map(len,samples[-1]))
  count=min(len(samples),max(1,min(6,640//w)))
  batches.append(samples[-count:])
  del samples[-count:]
 random.Random(42).shuffle(batches)
 opt=optimizer(.0001)
 model.train()
 model.enable_input_require_grads()
 model.gradient_checkpointing_enable(gradient_checkpointing_kwargs={'use_reentrant':False})
 checkpoint=Path(name+'.pt')
 start=0
 if checkpoint.exists():
  state=torch.load(checkpoint,map_location='cpu',weights_only=True)
  for k,v in model.named_parameters():
   if k in initial:v.data.copy_(state['params'][k])
  opt.load_state_dict(state['opt'])
  start=state['next']
  del state
 now=time.time()
 print(name,'starting',start,'of',len(batches))
 for j in range(start,len(batches)):
  b=batches[j]
  w=max(len(x+y) for x,y in b)
  inp=torch.tensor([[151643]*(w-len(x+y))+x+y for x,y in b],device='cuda')
  mask=torch.tensor([[0]*(w-len(x+y))+[1]*len(x+y) for x,y in b],device='cuda')
  n=max(len(y) for x,y in b)
  labels=torch.tensor([[-100]*(n-len(y))+y for x,y in b],device='cuda')
  logits=model(inp,attention_mask=mask,use_cache=False,logits_to_keep=n+1).logits[:,:-1].float()
  loss=torch.nn.functional.cross_entropy(logits.reshape(-1,logits.size(-1)),labels.flatten())
  if not torch.isfinite(loss):raise RuntimeError('nonfinite loss')
  (loss/4).backward()
  del logits
  if (j+1)%4==0 or j+1==len(batches):step(opt)
  if (j+1)%50==0 or j==start or j+1==len(batches):
   print(name,j+1,len(batches),loss.item(),round(time.time()-now,1),'seconds',torch.cuda.max_memory_allocated())
  if (j+1)%200==0 or j+1==len(batches):
   torch.save(dict(params={k:v.detach() for k,v in model.named_parameters() if k in initial},opt=opt.state_dict(),next=j+1),name+'.tmp')
   os.replace(name+'.tmp',checkpoint)
 model.gradient_checkpointing_disable()
 model.save_pretrained(name)
def rl():
 opt=optimizer(.000025)
 for rnd in range(2):
  rs=random.Random(44+rnd).sample(train,12)
  ys,s=roll(rs,4,'sample'+str(rnd))
  mixed=0
  for j,r in enumerate(rs):
   rewards=torch.tensor(s[j*4:j*4+4],device='cuda',dtype=torch.float)
   if not 0<sum(rewards)<4:continue
   mixed+=1
   x=tok.encode(prompt(r),add_special_tokens=False)
   for k,a in enumerate((rewards-rewards.mean())/rewards.std()):
    y=ys[4*j+k]
    ids=torch.tensor([x+y],device='cuda')
    logits=model(ids,use_cache=False,logits_to_keep=len(y)+1).logits[0,:-1].float()
    lp=-torch.nn.functional.cross_entropy(logits,ids[0,-len(y):],reduction='none')
    ratio=(lp-lp.detach()).exp()
    (-torch.minimum(ratio*a,ratio.clamp(.8,1.2)*a).mean()/4).backward()
  print('informative groups',mixed)
  if mixed:step(opt)
 model.save_pretrained('grpo')
for stage in sys.argv[1:]:
 if Path(stage+'.scores').exists():continue
 if stage in ('proof','multi'):sft(stage)
 if stage=='grpo':
  set_peft_model_state_dict(model,load_file('multi/adapter_model.safetensors'))
  rl()
 roll(test,1,stage)
