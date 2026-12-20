"""Rebuild the expanded development dataset. Only explicitly reviewed additions enter train."""
from pathlib import Path
from collections import defaultdict, Counter
import json,hashlib,re,sys
root=Path('dataset')
src=root/'release3'
work=root/'views4'
out=root/'release4'
out.mkdir(exist_ok=True)
def sha(b):return hashlib.sha256(b).hexdigest()
def read(p):return map(json.loads,p.read_text().splitlines())
def write(name,rows):
    p=out/name
    tmp=p.with_suffix('.tmp')
    tmp.write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows))
    tmp.replace(p)
def digest(x):return sha(json.dumps(x,sort_keys=True,ensure_ascii=False).encode())
assert sha((src/'train.jsonl').read_bytes())=='1b7b3167b56a75615e7dea1e10176084b08c6f63c254e88f855858e75d97dd4e'
assert sha((src/'manifest.jsonl').read_bytes())=='71df21f06841c4088939afab488dc5c0a446da7ad3e77553ae40bdc7fc5674fe'
base=defaultdict(dict)
for m,r in zip(read(src/'manifest.jsonl'),read(src/'train.jsonl'),strict=True):
    k=m['domain'],m['id']
    a=m['angle']
    assert a not in base[k] and m['status']=='audit_pass'
    base[k][a]=(m,r)
def valid(s):
    if not isinstance(s,str) or not s.strip() or re.search(r'[\x00-\x09\x0b-\x1f]|\ufffd|```',s):return False
    if s.count('$')%2 or '$$' in s:return False
    for math in s.split('$')[1::2]:
        if not math.strip():return False
        environments=[]
        for action,name in re.findall(r'\\(begin|end)\{([^{}]+)\}',math):
            if action=='begin':environments.append(name)
            elif not environments or environments.pop()!=name:return False
        if environments:return False
        depth=0
        for c in re.sub(r'\\[{}]','',math):
            depth+=(c=='{')-(c=='}')
            if depth<0:return False
        if depth:return False
    return True
def expand(x,target):
    for key in ['statement','solution','prompt','extension']:
        if not valid(x.get(key)):raise ValueError(key)
    st=x['statement']
    if '$' not in st or '$' not in x['solution']:raise ValueError('missing math')
    if not isinstance(x.get('issues'),list):raise ValueError('issues')
    alt=x['alternative']
    if alt is not None and (not valid(alt) or alt.strip()==x['solution'].strip()):raise ValueError('alternative')
    pairs={
      6:('Prove or refute the following claim. Give a textbook solution in LaTeX.\n'+st,x['solution']),
      7:('Translate this claim into a Lean 4 proposition. Return only the proposition.\n'+st,'```lean4\n'+target+'\n```'),
      9:('Formulate a precise conjecture for investigation.\n'+x['prompt'],st),
      10:('Give a generalization or special case and justify its verdict.\n'+st,x['extension'])}
    if alt:pairs[8]=('Give a different argument for this claim or its refutation.\n'+st+'\nFirst argument:\n'+x['solution'],alt)
    return pairs
drafts={};reviews={};flags=[];queue=[];edits=[]
previous={r['domain'] for r in read(out/'review.jsonl')} if (out/'review.jsonl').exists() else set()
for domain in sorted(previous.union(sys.argv[1:])):
    assert domain in {k[0] for k in base}
    for x in read(work/domain/'rows.jsonl'):
        k=domain,x['id']
        assert k in base and k not in drafts,k
        drafts[k]=x
    assert all(k in drafts for k in base if k[0]==domain),domain
    rp=work/('audit_'+domain)/'results.jsonl'
    if rp.exists():
        for r in read(rp):
            k=domain,r['id']
            assert k in drafts and k not in reviews
            reviews[k]=r
corrections={(d,r['id']):r for d in ('probability','integers','sequences','divisibility','lists','functions','algebra','matrices','counting','polynomials','orders','lattices','graphs','logic','geometry','relations','metrics','topology') for r in read(work/d/'corrections.jsonl')}
train=[];pending=[]
# Both sides are natural numbers embedded into Int in the redundant version.
aliases={('integers','int_abs_10'):'integers/int_dist_01'}
for k,cluster in base.items():
    if k in aliases:
        flags.append(dict(domain=k[0],id=k[1],source='semantic_duplicate',canonical=aliases[k]))
        if k in drafts:queue.append(dict(domain=k[0],id=k[1],sha256=digest(drafts[k])))
        continue
    m,original=cluster[1]
    target=original['messages'][1]['content'].split('\n',1)[1]
    assert sha(' '.join(target.split()).encode())==m['target_sha256']
    assert {1,2,3,5}<=cluster.keys()
    code=original['messages'][2]['content'].split('```lean4\n')[1].split('\n```')[0]
    assert cluster[5][1]['messages'][1]['content']==code
    if 4 in cluster:assert cluster[4][1]['messages'][2]['content'].endswith('```lean4\n'+code+'\n```')
    x=drafts.get(k)
    fixes={};pairs={};approved=False
    if x:
        h=digest(x)
        queue.append(dict(domain=k[0],id=k[1],sha256=h))
        review=reviews.get(k,{})
        approved=review.get('sha256')==h and review.get('status')=='pass'
        correction=corrections.get(k)
        corrected=bool(correction and review.get('status')=='flag' and
                       correction['before']==review.get('sha256') and correction['after']==h)
        approved=approved or corrected
        if review and not approved:
            reason=review.get('reason','No review reason') if review.get('sha256')==h else 'Draft changed since review'
            flags.append(dict(domain=k[0],id=k[1],source='review',reason=reason))
        try:
            if k[0]=='algebra':
                x={a:v.replace(chr(92)*2,chr(92)) if isinstance(v,str) else v for a,v in x.items()}
            if k[0]=='orders':
                x={a:re.sub(r'\\nle(?![a-zA-Z])',lambda _:r'\nleq ',v) if isinstance(v,str) else v for a,v in x.items()}
            pairs=expand(x,target)
            fixes=x.get('fixes',{})
            if not isinstance(fixes,dict) or any(a not in ['1','2','3','4','5'] or not valid(s) for a,s in fixes.items()):raise ValueError('fixes')
        except (KeyError,ValueError) as e:
            flags.append(dict(domain=k[0],id=k[1],reason=str(e)))
            approved=False
        if x.get('issues') and not (approved and fixes):
            flags.append(dict(domain=k[0],id=k[1],reason=x['issues']))
            continue
    for a,(meta,row) in cluster.items():
        assert meta['target_sha256']==m['target_sha256'] and meta['verdict']==m['verdict']
        old=row['messages'][2]['content']
        new=fixes.get(str(a),old) if approved else old
        if a==1 and new!=old:
            new='[VERDICT] '+meta['verdict']+'\n[REASONING] '+new+'\n[LEAN4_PROOF]\n' + old.split('[LEAN4_PROOF]\n',1)[1]
            assert new.split('[LEAN4_PROOF]\n')[1]==old.split('[LEAN4_PROOF]\n')[1]
        if a==4 and new!=old:
            new+='\n```lean4\n'+code+'\n```'
            assert new.split('```lean4\n')[1]==old.split('```lean4\n')[1]
        if new!=old:
            edits.append(dict(domain=k[0],id=k[1],angle=a,old=old,new=new))
            row['messages'][2]['content']=new
            meta=dict(meta,post_review_edit='release4_prose')
        train.append((meta,row))
    for a,(q,answer) in sorted(pairs.items()):
        dest=train if approved else pending
        meta=dict(m,angle=a,status='reviewed_extension' if approved else 'draft',draft_sha256=h)
        meta.pop('post_review_edit',None)
        if corrected:meta['post_review_edit']=f'coordinator_{k[0]}_correction'
        dest.append((meta,dict(messages=[original['messages'][0],dict(role='user',content=q),dict(role='assistant',content=answer)])))
prompts=defaultdict(list)
for m,r in train+pending:
    if m['angle']>=6:
        prompts[' '.join(r['messages'][1]['content'].split())].append((m['domain'],m['id'],m['angle']))
collisions={k for group in prompts.values() if len(group)>1 for k in group}
if collisions:
    for group in prompts.values():
        if len(group)>1:flags.append(dict(source='repeated_prompt',members=group))
    def collision(item):
        m=item[0]
        return (m['domain'],m['id'],m['angle']) in collisions
    for m,r in filter(collision,train):
        pending.append((dict(m,status='duplicate_prompt'),r))
    train=[item for item in train if not collision(item)]
for name,items in [('train',train),('pending',pending)]:
    assert len({(m['target_sha256'],m['angle']) for m,r in items})==len(items)
    write(name+'.jsonl',[r for m,r in items])
    write(name+'.manifest.jsonl',[dict(m,row=i) for i,(m,r) in enumerate(items,1)])
    print(name,len(items),Counter(m['angle'] for m,r in items))
for name,items in [('review',queue),('flags',flags),('edits',edits)]:write(name+'.jsonl',items)
print('edits',len(edits),'flags',len(flags))
