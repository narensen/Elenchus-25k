"""Bind pilot candidates to the larger scan and explain differences without approving any."""
from collections import Counter
import json
import re
from select_pilot import work, Screen, protect, verify, sha, lines, write

verify()
out=work/'v2_context'
assert sha((out/'supply.jsonl').read_bytes())=='c2d2e283dcc10d8000fa4cc016cbfa34cd5fcab16a438033ceb669157af0acc5'
assert sha((work/'candidates.jsonl').read_bytes())=='9aac7d196694f3d5c10b0f4c8ccb5b8a0974aa3937424e8644cece144a8271ac'
pilot={r['id']:r for r in lines(work/'candidates.jsonl')}
supply={r['id']:r for r in lines(out/'supply.jsonl')}
assert len(pilot)==200 and len(supply)==3645
screen=Screen()
protect(screen)
prior={}
topics=Counter()
cases=[]
for src in ['book','gsm']:
    for row in lines(work/(src+'_pool.jsonl')):
        uid=row['id']
        text=row['question']
        digest=sha(json.dumps([text,row['solution']],ensure_ascii=False).encode())
        if uid in pilot:
            assert pilot[uid]['pair_sha256']==digest
            reason='pending_independent_review'
            other=None
            if uid not in supply:
                family=';'.join(re.sub(r'[\d.]+','N',s.replace(' ','')) for s in re.findall(r'<<([^=]+)=',row['solution']))
                other=prior.get((family,row['topic']))
                if other:
                    reason='same_pattern_and_topic'
                else:
                    reason,other=screen.check(text) or ('unresolved',None)
            cases.append(dict(id=uid,pair_sha256=digest,reason=reason,conflict=other,
                              disposition='pending' if uid in supply else 'exclude'))
        if uid in supply:
            r=supply[uid]
            assert digest==r['pair_hash']
            prior[r['family'],row['topic']]=uid
            screen.add(uid,text)
            topics[src+' / '+row['topic']]+=r['tokens']
assert len(cases)==200 and sum(topics.values())==578395
write('v2_context/reconciliation.jsonl',cases)
stats=dict(reasons=Counter(c['reason'] for c in cases),topics=dict(topics.most_common()),approved=0)
(out/'coverage.json').write_text(json.dumps(stats,indent=2)+'\n')
print(stats['reasons'],topics.most_common(10))
