"""Local research inventory only. Keep each source license separate."""
import sys, subprocess, json, collections, re, os
from pathlib import Path
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parent))
from select_pilot import verify, protect, Screen, lines, sha, Tokenizer, work
verify()
subprocess.run(['bash','sources.sh'],cwd=here,check=True)
screen=Screen()
protect(screen)
for pool in ['gsm','book']:
    for r in lines(work/(pool+'_pool.jsonl')):
        screen.add(r['id'],r['question'])
tok=Tokenizer.from_file(str(Path.home()/'.cache/elenchus/qwen-math/tokenizer.json'))
env=dict(os.environ,NODE_PATH=str(Path.home()/'.cache/elenchus/history-math/node_modules'))
summary={}
seen=set()
for src in ['algebra','stats','calc']:
    file=here/'work'/(src+'.jsonl')
    counts=collections.Counter()
    topics=collections.Counter()
    rev=subprocess.check_output(['git','rev-parse','HEAD'],cwd=(work/'book' if src=='algebra' else here/'work'/src),text=True).strip()
    records=lines(file)
    if not records:
        raise ValueError(src)
    rendered=subprocess.check_output(['node',str(work.parent/'render.js')],input=file.read_bytes(),env=env)
    decisions=[]
    for r,v in zip(records,map(json.loads,rendered.splitlines()),strict=True):
        uid=r['id']
        assert uid==v['id'] and uid not in seen
        seen.add(uid)
        repo=work/'book' if src=='algebra' else here/'work'/src
        mid=r.get('module',uid.split('-')[0])
        assert r.get('git_revision',rev)==rev
        assert sha((repo/'modules'/mid/'index.cnxml').read_bytes())==r['raw_sha256']
        q,a=r['question'],r['solution']
        n=len(tok.encode(a,add_special_tokens=False).ids)+1
        hit=screen.check(q)
        reason='pending_review'
        if v['errors'] or (q+a).count(r'\(')!=v['count'] or (q+a).count(r'\)')!=v['count']:
            reason='render'
        elif re.search(r'\b(earlier|previous|above|below|this section|figure|table|example \d|as before|graph shown)\b',q+' '+a,re.I):
            reason='context'
        elif len(tok.encode(q,add_special_tokens=False).ids)+n>1450 or n<40:
            reason='length'
        elif hit:
            reason=hit[0]
        else:
            screen.add(uid,q)
            topics[r['topic']]+=n
        counts[reason]+=1
        decisions.append(dict(id=uid,revision=rev,reason=reason,tokens=n,match=hit,hash=sha(json.dumps([q,a],ensure_ascii=False).encode())))
    (here/'work'/(src+'.screen.jsonl')).write_text(''.join(json.dumps(x)+'\n' for x in decisions))
    summary[src]=dict(raw=len(records),sha256=sha(file.read_bytes()),counts=counts,tokens=sum(topics.values()),topics=topics,approved=0)
    print(src,len(records),counts,sum(topics.values()),topics.most_common(4))
(here/'inventory.json').write_text(json.dumps(summary,indent=2)+'\n')
