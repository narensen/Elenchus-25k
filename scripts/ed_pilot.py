"""Development diagnostics only. Never use these published labels as a blind test."""
import json, hashlib, re, csv
from pathlib import Path
from collections import Counter, defaultdict
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.model_selection import LeaveOneGroupOut, StratifiedKFold
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import balanced_accuracy_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
root=Path('dataset/release')
out=Path('paper/pilot')
out.mkdir(exist_ok=True,parents=True)
def read(n):return map(json.loads,(root/(n+'.jsonl')).read_text().splitlines())
def save(n,rows):
    (out/n).write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows))
claims=[]
seen=set()
for i,(m,r) in enumerate(zip(read('manifest'),read('train'),strict=True),1):
    assert m['status']=='audit_pass' and m['row']==i
    if m['angle']!=1:continue
    target=' '.join(r['messages'][1]['content'].split('\n',1)[1].split())
    key=hashlib.sha256(target.encode()).hexdigest()
    assert key==m['target_sha256'] and key not in seen
    seen.add(key)
    claims.append(dict(key=key,domain=m['domain'],target=target,verdict=m['verdict'],row=i))
save('claims.jsonl',claims)
save('prompts.jsonl',[dict(key=r['key'],target=r['target']) for r in claims])
X=np.array([r['target'] for r in claims])
y=np.array([r['verdict']=='PROVEN' for r in claims],int)
g=np.array([r['domain'] for r in claims])
features=np.array([[len(s)]+[s.count(t) for t in '∀∃→↔¬∧∨=<>≤≥≠()[],:'] for s in X])
def classifier():return LogisticRegression(alpha=1,class_weight='balanced',max_iter=1000)
stats={}
for name,folds in [('random',StratifiedKFold(5,shuffle=True,random_state=2027).split(X,y)),('domain',LeaveOneGroupOut().split(X,y,g))]:
    preds={k:np.full(len(X),-1) for k in ['shape','character']}
    for a,b in folds:
        if name=='domain':assert set(g[a]).isdisjoint(g[b])
        for k,data,prep in [('shape',features,StandardScaler()),('character',X,TfidfVectorizer(analyzer='char',ngram_range=(2,5),lowercase=False))]:
            preds[k][b]=make_pipeline(prep,classifier()).fit(data[a],y[a]).predict(data[b])
    for k,p in preds.items():
        assert min(p)>=0
        stats[name+'_'+k]=round(float(balanced_accuracy_score(y,p)),4)
        for r,v in zip(claims,p):r[name+'_'+k]=int(v)
save('predictions.jsonl',claims)
# Conservative string join on complete statements. Drop one top-level implication premise.
def cuts(s):
    depth=0
    start=0
    for i,c in enumerate(s):
        if c in '([{⟨':depth+=1
        if c in ')]}⟩':depth-=1
        if depth:continue
        if c==',':start=i+1
        if c=='→':
            prem=s[start:i].strip()
            if prem and '∀' not in prem and '∃' not in prem:
                yield prem, ' '.join((s[:start]+' '+s[i+1:]).split())
            start=i+1
lookup={r['target']:r for r in claims}
pairs=[]
for r in claims:
    if r['verdict']!='PROVEN':continue
    for h,t in cuts(r['target']):
        if t in lookup:
            q=lookup[t]
            pairs.append(dict(seed=r['key'],variant=q['key'],removed=h,variant_label=q['verdict'],same_domain=r['domain']==q['domain']))
save('candidate_pairs.jsonl',pairs)
stats['candidate_pairs']=dict(Counter(p['variant_label'] for p in pairs))
stats['claims']=len(X)
stats['domains']=len(set(g))
stats['release_sha256']=hashlib.sha256((root/'train.jsonl').read_bytes()).hexdigest()
(out/'metrics.json').write_text(json.dumps(stats,indent=2)+'\n')
print(stats)
with (out/'human_review.csv').open('w') as f:
    w=csv.writer(f)
    w.writerow(['key','target','release_row','verdict_correct','explanation_correct','witness_or_assumption_issue','notes'])
    for domain in sorted(set(g)):
        for verdict in ['PROVEN','BROKEN']:
            pool=sorted((r for r in claims if r['domain']==domain and r['verdict']==verdict),key=lambda r:r['key'])
            for r in pool[:5]:w.writerow([r['key'],r['target'],r['row'],'','','',''])
