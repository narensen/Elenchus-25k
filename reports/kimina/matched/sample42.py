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
  ids=model.generate(**b,max_new_tokens=128,num_return_sequences=n,do_sample=True,temperature=.6,top_p=.95,top_k=0,pad_token_id=151643,stop_strings=[fence],tokenizer=tok)
 return ids[:,b.input_ids.size(1):].tolist()
def cut(ids):
 for i,t in enumerate(ids):
  if t in (151645,151643) or fence in tok.decode(ids[max(0,i-2):i+1]):return ids[:i+1]
 return ids
def roll(rs,n,name):
 rows=[];seq=[]
 for i in range(0,len(rs),8//n):
  print(name,i,flush=True)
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
from peft import get_peft_model_state_dict
torch.manual_seed(seed)
roll(ext,1,"sample42_base_ext")
weights=load_file('../full/grpo/adapter_model.safetensors')
set_peft_model_state_dict(model,weights)
actual=get_peft_model_state_dict(model)
assert weights.keys()==actual.keys() and all(torch.equal(v,actual[k].cpu()) for k,v in weights.items())
torch.manual_seed(seed)
roll(ext,1,'sample42_grpo_ext')
