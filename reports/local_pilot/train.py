# Run from repo root: OPENBLAS_NUM_THREADS=1 uv run --no-project --with scikit-learn==1.10.0 python reports/local_pilot/train.py
from pathlib import Path
import json, joblib, numpy as np
from sklearn.pipeline import make_pipeline
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.neural_network import MLPClassifier
from sklearn.model_selection import GroupKFold
from sklearn.metrics import confusion_matrix, balanced_accuracy_score
root=Path('dataset/release4_checked')
out=Path(__file__).parent
rows=[]
for line,meta in zip(open(root/'train.jsonl'),open(root/'train.manifest.jsonl'),strict=True):
    t=json.loads(meta)
    if t['angle']!=1: continue
    q=json.loads(line)['messages'][-2]['content']
    rows.append((q.removeprefix('Decide this Lean 4 claim and give a certificate.\n'),t['verdict']=='PROVEN',t['domain'],t['id']))
x,y,g,ids=map(np.array,zip(*rows))
assert len(set(x))==len(x)==1788
def model():
    return make_pipeline(TfidfVectorizer(analyzer='char',ngram_range=(2,5),min_df=3,lowercase=False,dtype=np.float32),
        MLPClassifier(hidden_layer_sizes=(32,),random_state=42,max_iter=60,batch_size=64,learning_rate_init=.005,tol=.001))
pred=np.zeros_like(y)
base=np.zeros_like(y)
for tr,te in GroupKFold(6).split(x,y,g):
    assert not set(g[tr]) & set(g[te])
    pred[te]=model().fit(x[tr],y[tr]).predict(x[te])
    base[te]=y[tr].mean()>.5
res=dict(n=len(x),accuracy=float((pred==y).mean()),majority=float((base==y).mean()),balanced=float(balanced_accuracy_score(y,pred)),matrix=confusion_matrix(y,pred).tolist(),domains={str(k):round(float((pred[g==k]==y[g==k]).mean()),3) for k in sorted(set(g))})
m=model().fit(x,y)
joblib.dump(m,out/'classifier.joblib',compress=3)
assert np.array_equal(joblib.load(out/'classifier.joblib').predict(x),m.predict(x))
res['params']=sum(z.size for z in m[-1].coefs_+m[-1].intercepts_)
(out/'metrics.json').write_text(json.dumps(res,indent=2)+'\n')
print(res)
