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
train,test=[json.load(open(n+'.data')) for n in ('train','test')]
assert all(all(json.load(open(n+'reference.scores'))) for n in ('train','test'))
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
 return chat('Think about and solve the following problem step by step in Lean 4.\n# Problem:Prove the formal statement.\n# Formal statement:\n'+fence+'lean4\n'+stmt+fence+'\n')+fence+'lean4\n'+stmt
def generate(rs,n):
 model.eval()
 b=tok([prompt(r) for r in rs],padding=True,return_tensors='pt',add_special_tokens=False).to('cuda')
 with torch.no_grad():
  ids=model.generate(**b,max_new_tokens=112,num_return_sequences=n,do_sample=n>1,temperature=.75 if n>1 else 1.,top_p=1.,top_k=0 if n>1 else 50,pad_token_id=151643,stop_strings=[fence],tokenizer=tok)
 return ids[:,b.input_ids.size(1):].tolist()
def cut(ids):
 for i,t in enumerate(ids):
  if t in (151645,151643) or fence in tok.decode(ids[max(0,i-2):i+1]):return ids[:i+1]
 return ids
def roll(rs,n,name):
 rows=[];seq=[]
 for i in range(0,len(rs),12//n):
  batch=rs[i:i+12//n]
  for j,y in enumerate(generate(batch,n)):
   r=batch[j//n];y=cut(y)
   p=textwrap.dedent(tok.decode(y,skip_special_tokens=True).split(fence)[0]).strip()
   rows.append((r['goal'],p));seq.append(y)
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
 model.train()
 opt=optimizer(.00015)
 for epoch in range(2):
  pairs=[]
  for i,r in enumerate(train):
   proof=(prompt(r),textwrap.indent(r['proof'],'  ')+'\n'+fence)
   a=['2','3','5','6'][(i+epoch)%4]
   aux=(chat(['Explain the method','Analyze the hypotheses','Give intuition','Give a textbook solution'][int(a)-2 if int(a)<4 else int(a)-3]+' for this claim:\n'+r['q']),r[a])
   pairs.extend([proof,proof if name=='proof' else aux])
  pairs=[(tok.encode(x,add_special_tokens=False),tok.encode(y,add_special_tokens=False)+[151645]) for x,y in pairs]
  pairs.sort(key=lambda p:len(p[0])+len(p[1]))
  batches=[pairs[j:j+4] for j in range(0,len(pairs),4)]
  random.Random(42+epoch).shuffle(batches)
  print(name,epoch,'completion tokens',sum(len(y) for x,y in pairs),'max length',max(len(x+y) for x,y in pairs))
  for j,b in enumerate(batches):
   w=max(len(x+y) for x,y in b)
   inp=torch.tensor([x+y+[151643]*(w-len(x+y)) for x,y in b],device='cuda')
   lab=torch.tensor([[-100]*len(x)+y+[-100]*(w-len(x+y)) for x,y in b],device='cuda')
   loss=model(inp,labels=lab,use_cache=False).loss
   (loss/2).backward()
   if j%2:step(opt)
  print('loss last',loss.item(),'peak',torch.cuda.max_memory_allocated())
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
 if stage in ('proof','multi'):sft(stage)
 if stage=='grpo':
  set_peft_model_state_dict(model,load_file('multi/adapter_model.safetensors'))
  rl()
 roll(test,1,stage)
