import os,torch,json,random,textwrap,hashlib,sys
from pathlib import Path
from transformers import AutoTokenizer,AutoModelForCausalLM
from peft import LoraConfig,get_peft_model,set_peft_model_state_dict
from safetensors.torch import load_file
from verify_long import verify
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
from peft import get_peft_model_state_dict
import subprocess
weights=load_file('../full/grpo/adapter_model.safetensors')
set_peft_model_state_dict(model,weights)
assert all(torch.equal(v,get_peft_model_state_dict(model)[k].cpu()) for k,v in weights.items())
model.eval()
limit=model.config.max_position_embeddings
prompts=[tok.encode(prompt(r),add_special_tokens=False) for r in ext]
def stopped(y):
 return y[-1] in (151645,151643) or fence in tok.decode(y)
def save(obj,p):
 tmp=Path(p+'.tmp')
 tmp.write_text(json.dumps(obj,ensure_ascii=False))
 tmp.replace(p)
def run(arm,cap):
 old='sample42_'+arm+'_ext'
 name='long42_'+arm+'_ext'
 orig=json.load(open(old+'.tokens'))
 assert [q for q,p in json.load(open(old+'.json'))]==[r['goal'] for r in ext]
 seq=json.load(open(name+'.tokens')) if Path(name+'.tokens').exists() else orig.copy()
 assert all(y[:len(x)]==x for x,y in zip(orig,seq,strict=True))
 ids=[i for i,y in enumerate(seq) if not stopped(y) and len(y)<min(cap,limit-len(prompts[i]))]
 print(arm,cap,'remaining',len(ids),flush=True)
 ids.sort(key=lambda i:len(prompts[i])+len(seq[i]))
 size=8 if cap<=2048 else 3 if cap<=8192 else 2
 for j in range(0,len(ids),size):
  ix=ids[j:j+size]
  xs=[prompts[i]+seq[i] for i in ix]
  width=max(map(len,xs))
  n=min(limit-width,min(cap-len(seq[i]) for i in ix))
  assert n>0
  x=torch.tensor([[151643]*(width-len(z))+z for z in xs],device='cuda')
  mask=torch.tensor([[0]*(width-len(z))+[1]*len(z) for z in xs],device='cuda')
  torch.manual_seed(seed+cap+ix[0])
  with torch.inference_mode():
   result=model.generate(input_ids=x,attention_mask=mask,max_new_tokens=n,use_cache=True,do_sample=True,temperature=.6,top_p=.95,top_k=0,eos_token_id=[151645,151643],pad_token_id=151643,stop_strings=[fence],tokenizer=tok)
  for i,new in zip(ix,result[:,width:].tolist()):
   for k,t in enumerate(new):
    if t in (151645,151643):
     new=new[:k+1];break
   seq[i]=seq[i]+new
  save(seq,name+'.tokens')
  print(arm,cap,j+len(ix),len(ids),'unfinished',sum(not stopped(y) for y in seq),flush=True)
 if any(not stopped(y) and len(y)<min(cap,limit-len(prompts[i])) for i,y in enumerate(seq)):
  return run(arm,cap)
 rows=[]
 for r,y in zip(ext,seq):
  raw=tok.decode(y,skip_special_tokens=True).split(fence)[0]
  rows.append((r['goal'],textwrap.dedent('  '+raw).strip()))
 stage=f'ctx{cap}_{arm}_ext'
 save(rows,stage+'.json')
 save([len(y) for y in seq],stage+'.lengths')
 verify(stage)
 subprocess.run([sys.executable,'confirm.py',stage],check=True)
for cap in (512,2048,8192,limit):
 for arm in ['grpo','base']:
  if Path(f'ctx{cap}_{arm}_ext.replay.json').exists():continue
  if arm=='base':
   with model.disable_adapter():run(arm,cap)
  else:run(arm,cap)
