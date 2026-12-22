import torch,json
from transformers import AutoTokenizer,AutoModelForCausalLM
from pathlib import Path
from peft import PeftModel
path=Path.home()/'.cache/elenchus/kimina'
tok=AutoTokenizer.from_pretrained(path,padding_side='left')
model=AutoModelForCausalLM.from_pretrained(path,torch_dtype=torch.bfloat16).cuda().eval()
qs=['Suppose f maps natural numbers to natural numbers, f(1)=1 and f(x+y)=f(x)+f(y) for all x,y. Must f(0)=0? Which assumption can we drop?', 'For natural numbers a,b,c, does a+b=c imply a*c=b*c?', 'Does every even-length list of natural numbers keep its length after duplicate elements are removed?', 'For natural numbers a,b, if b divides a, must gcd(a,b)=b? Address b=0.', 'Suppose x,y are real numbers and x squared equals y squared. Must x=y? Give a sufficient extra sign condition.', 'If a real sequence converges to 0, must the series of its terms converge?']
json.dump(qs,open('questions.json','w'))
texts=[tok.apply_chat_template([dict(role='system',content='You are a mathematics tutor.'),dict(role='user',content=q+' Give a concise textbook explanation in English, with a proof or a checked counterexample. No Lean code. Limit your answer to 100 words.')],tokenize=False,add_generation_prompt=True) for q in qs]
b=tok(texts,padding=True,return_tensors='pt',add_special_tokens=False).to('cuda')
for n in ['grpo','multi','proof','base']:
 if n=='grpo':model=PeftModel.from_pretrained(model,'../full/grpo',adapter_name=n)
 elif n=='base':model.disable_adapter_layers()
 else:model.load_adapter('../full/'+n,adapter_name=n);model.set_adapter(n)
 model.eval()
 with torch.inference_mode():out=model.generate(**b,max_new_tokens=256,do_sample=False,pad_token_id=151643)
 ans=tok.batch_decode(out[:,b.input_ids.shape[1]:],skip_special_tokens=True)
 json.dump(ans,open(n+'.json','w'),ensure_ascii=False,indent=2)
 print(n,[len(a) for a in ans],flush=True)
