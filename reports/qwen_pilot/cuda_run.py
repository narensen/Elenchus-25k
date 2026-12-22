import json,torch,random,pathlib
from transformers import AutoTokenizer,AutoModelForCausalLM
from peft import LoraConfig,get_peft_model
torch.manual_seed(42)
random.seed(42)
out=pathlib.Path(__file__).parent
rows=json.loads((out/'grid.json').read_text())
assert len(rows)==176 and not set(x[0] for x in rows[:128])&set(x[0] for x in rows[128:])
assert torch.cuda.is_available()
print(torch.cuda.get_device_name(),torch.__version__,flush=True)
out=out/'cuda'
out.mkdir(exist_ok=True)
path='/tmp/elen-qwen'
tok=AutoTokenizer.from_pretrained(path,padding_side='left')
base=AutoModelForCausalLM.from_pretrained(path,torch_dtype=torch.float32).cuda().eval()
model=get_peft_model(base,LoraConfig(r=8,lora_alpha=16,target_modules=['model.layers.23.mlp.down_proj'],task_type='CAUSAL_LM'))
model.print_trainable_parameters()
choices=[tok.encode(x)[0] for x in 'ABCDEF']
prompts=['Lean 4. Choose a closing tactic: A omega, B simp, C grind, D aesop, E decide, F ring.\ntheorem claim : ('+q+') := by\nAnswer:' for d,q,r in rows]
rewards=torch.tensor([r for d,q,r in rows],device='cuda',dtype=torch.float32)
# Cache the frozen backbone. Only the last MLP down projection has LoRA.
proj=base.model.layers[-1].mlp.down_proj
cache=[]
def capture(module,args,result):
 cache.append(args[0][:,-1].clone())
hook=proj.register_forward_hook(capture)
with torch.no_grad():
 hidden=[]
 norm_hook=base.model.norm.register_forward_pre_hook(lambda mod,args: hidden.append(args[0][:,-1].clone()))
 for i in range(0,len(rows),8):
  batch=tok(prompts[i:i+8],padding=True,return_tensors='pt').to('cuda')
  base.model(**batch,use_cache=False)
  if i==0: print('first batch ready',flush=True)
 hook.remove()
 features=torch.cat(cache)
 norm_hook.remove()
 residual=torch.cat(hidden)
 weights=base.lm_head.weight[choices].detach()
def policy(ids):
 delta=proj.lora_B['default'](proj.lora_A['default'](features[ids]))*proj.scaling['default']
 z=base.model.norm(residual[ids]+delta)
 return torch.nn.functional.linear(z,weights).log_softmax(-1)
results={}
@torch.no_grad()
def evaluate(stage):
 model.eval()
 lp=torch.cat([policy(list(range(i,i+8))) for i in range(128,176,8)])
 r=rewards[128:]
 results[stage]=dict(passed=int(r.gather(1,lp.argmax(1,keepdim=True)).sum()),expected=float((lp.exp()*r).sum()/48),actions=lp.argmax(1).tolist())
 print(stage,results[stage],flush=True)
 (out/'metrics.json').write_text(json.dumps(results,indent=2))
 model.train()
results['constant']=rewards[128:].sum(0).tolist()
results['oracle']=int(rewards[128:].amax(1).sum())
evaluate('base')
train=[i for i in range(128) if rewards[i].sum()>0]
print('train',len(train),results['constant'],results['oracle'],flush=True)
for stage,lr in [('sft',.0002),('grpo',.00005)]:
 opt=torch.optim.AdamW([p for p in model.parameters() if p.requires_grad],lr=lr)
 if stage=='grpo':
  with torch.no_grad():ref={i:policy([i])[0] for i in train}
  informative=0
 for epoch in range(2):
  random.shuffle(train)
  for j in range(0,len(train),8):
   ids=train[j:j+8]
   r=rewards[ids]
   if stage=='sft':
    loss=-(policy(ids)*r/r.sum(1,keepdim=True)).sum(1).mean()
   else:
    with torch.no_grad():
     old=policy(ids)
     actions=torch.multinomial(old.exp(),16,replacement=True)
     scores=r.gather(1,actions)
     informative+=int((scores.std(1)>0).sum())
     adv=(scores-scores.mean(1,keepdim=True))/(scores.std(1,keepdim=True)+1e-6)
    reference=torch.stack([ref[i] for i in ids])
    lp=policy(ids)
    ratio=(lp-old).gather(1,actions).exp()
    loss=-torch.minimum(ratio*adv,ratio.clamp(.8,1.2)*adv).mean()+.04*(lp.exp()*(lp-reference)).sum(1).mean()
   opt.zero_grad()
   loss.backward()
   torch.nn.utils.clip_grad_norm_(model.parameters(),1.)
   opt.step()
 if stage=='grpo':results['informative_groups']=informative
 with torch.no_grad():
  direct=base(**tok(prompts[128:130],padding=True,return_tensors='pt').to('cuda'),logits_to_keep=1).logits[:,0,choices].log_softmax(-1)
  assert torch.allclose(direct,policy([128,129]),atol=0.001)
 model.save_pretrained(out/stage)
 evaluate(stage)

print('peak bytes',torch.cuda.max_memory_allocated())
