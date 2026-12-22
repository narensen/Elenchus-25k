import sys,json,torch,hashlib
from transformers import AutoTokenizer,AutoModelForCausalLM
from peft import PeftModel
from pathlib import Path
arm=sys.argv[1]
path=Path.home()/'.cache/elenchus'/('kimina' if arm.startswith('kimina') else 'qwen-math')
digest='8eeb38242eec989e56aebbd23541f81ba770475556b7fd80038229959bf44e29' if arm.startswith('kimina') else '08faf1e950173bb44c11d26df28c55da7237dc55c77dbc1cbae4a5d7584540d9'
with open(path/'model.safetensors','rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()==digest
tok=AutoTokenizer.from_pretrained(path,padding_side='left')
model=AutoModelForCausalLM.from_pretrained(path,torch_dtype=torch.bfloat16).cuda()
if arm=='qwen_sft':model=PeftModel.from_pretrained(model,'multi')
if arm=='kimina_grpo':model=PeftModel.from_pretrained(model,'../kimina/full/grpo')
model.eval()
out=Path(arm);out.mkdir(exist_ok=True)
rows=list(map(json.loads,open('test.jsonl')))
assert len(set(r['unique_id'] for r in rows))==len(rows)==500
for i in range(0,int(sys.argv[2]) if len(sys.argv)>2 else 500,8):
 dest=out/f'{i:03}.json'
 if dest.exists():continue
 batch=rows[i:i+8]
 texts=[tok.apply_chat_template([dict(role='system',content='You are a mathematics tutor.'),dict(role='user',content=r['problem']+r' Solve step by step in English. Put the final answer in \boxed{}.')],tokenize=False,add_generation_prompt=True) for r in batch]
 b=tok(texts,return_tensors='pt',padding=True,add_special_tokens=False).to('cuda')
 assert b.input_ids.shape[1]+2048<=4096
 with torch.inference_mode():
  gen=model.generate(**b,use_cache=True,max_new_tokens=2048,do_sample=False,temperature=1.,top_p=1.,top_k=50,pad_token_id=151643,eos_token_id=[151643,151645])[:,b.input_ids.shape[1]:]
 answers=[dict(id=r['unique_id'],text=t,capped=not any(z in (151643,151645) for z in y)) for r,t,y in zip(batch,tok.batch_decode(gen,skip_special_tokens=True),gen.tolist(),strict=True)]
 tmp=dest.with_suffix('.tmp');tmp.write_text(json.dumps(answers));tmp.replace(dest)
 print(arm,i+len(batch),flush=True)
