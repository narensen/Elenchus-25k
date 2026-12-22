import os,torch,json,random,textwrap,hashlib,sys
from pathlib import Path
from transformers import AutoTokenizer,AutoModelForCausalLM
from peft import LoraConfig,get_peft_model,set_peft_model_state_dict
from safetensors.torch import load_file

os.chdir(Path(__file__).resolve().parent)
torch.manual_seed(42)
path=Path.home()/'.cache/elenchus/qwen-math'
with open(path/'model.safetensors','rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()=='08faf1e950173bb44c11d26df28c55da7237dc55c77dbc1cbae4a5d7584540d9'
import pickle,time
tok=AutoTokenizer.from_pretrained(path,padding_side='left')
base=AutoModelForCausalLM.from_pretrained(path,torch_dtype=torch.bfloat16).cuda()
model=get_peft_model(base,LoraConfig(r=8,lora_alpha=16,target_modules=['q_proj','v_proj'],task_type='CAUSAL_LM'))
model.print_trainable_parameters()
print(torch.cuda.get_device_name())
initial={k:v.detach().clone() for k,v in model.named_parameters() if v.requires_grad}
def optimizer(lr):
 return torch.optim.AdamW([v for v in model.parameters() if v.requires_grad],lr=lr)
def step(opt):
 torch.nn.utils.clip_grad_norm_(model.parameters(),1.,error_if_nonfinite=True)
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
 opt=optimizer(.00005)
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
sft('multi')
