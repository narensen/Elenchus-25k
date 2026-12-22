"""Run from the project root. Keep original held seals and attempts immutable."""
from pathlib import Path
import hashlib,json,re
R=Path('research/history_night')
D=Path(__file__).parent
def read(p):return json.loads(p.read_bytes())
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,obj):
    data=(json.dumps(obj,ensure_ascii=False,indent=2)+'\n').encode()
    if p.exists():assert p.read_bytes()==data
    else:
        with p.open('xb') as f:f.write(data)
def certificate(t,n):
    # Parse data only, never evaluate logged tool code.
    for line in (R/'r1144/history-r1144-11.log').read_text().splitlines():
        code=json.loads(line).get('part',{}).get('state',{}).get('input',{}).get('code','')
        m=re.search(r'const cert'+str(t)+r' = \[(.*?)\]',code,re.S)
        if m:break
    encoded=''.join(re.findall("'([^']+)'",m[1]))
    bits=re.sub(r'([01])\^\{(\d+)\}',lambda match:match[1]*int(match[2]),encoded)
    assert len(bits)==n and set(bits)=={'0','1'}
    for color,k in [('0',3),('1',t)]:
        for d in range(1,(n-1)//(k-1)+1):
            for a in range(n-(k-1)*d):
                assert bits[a:a+d*k:d]!=color*k
    return [x for x,c in enumerate(bits,1) if c=='0']
def green(m):
    _,_,t,kind=m['name'].split('_')
    t=int(t); n={29:868,30:903}[t]
    eq=kind=='eq'
    statement=f'Let W(3,{t}) be the least N for which every red-blue coloring of 1 through N contains a red three-term arithmetic progression or a blue {t}-term arithmetic progression, with positive common difference. '
    if eq:
        statement+=f'Prove that W(3,{t}) is not {n}.'
        loc='Chowdhury, Codel and Heule, A Linear Weight Transfer Rule for Local Search, §6.3, pp. 13–14, https://www.cs.cmu.edu/~mheule/publications/NFM23.pdf#page=13'
        evidence=f'The authors report a satisfying assignment to Green-{t}-{n}-SAT and the bound {n+1}. This argument invokes their published result. The assignment itself was not locally replayed.'
        method=f'Encode each position by a Boolean variable true for red. For each three-term progression require at least one negative literal, and for each {t}-term progression at least one positive literal.'
        argument=f'The clause families exclude all-red triples and all-blue {t}-term progressions respectively. Section 6.3 reports satisfiability on {n} positions. Thus a coloring avoids both patterns there. Restriction gives avoiding colorings on every shorter initial segment. The ordinary van der Waerden theorem guarantees existence of a threshold, so W(3,{t}) is at least {n+1}. This contradicts the proposed equality.'
        exercise=f'Derived exercise. Does this establish equality at {n+1}? No. One would also have to exclude every avoiding coloring on that larger interval.'
    else:
        statement+=f'Prove W(3,{t}) ≥ {n}.'
        loc=f'Green14 source, W_3_{t}_lower, pointing to Ahmed, Kullmann and Snevily, Table 2. Explicit reconstructed witness in this argument.'
        red=certificate(t,n-1)
        evidence=f'Independently enumerated all allowed starts and steps for both colors on {n-1} positions using the logged run-length data from history-r1144-11.'
        method='Use an explicit two-coloring and check every progression by its first term and common difference.'
        argument=f'On 1 through {n-1}, color precisely these positions red and the rest blue: {red}. For each pair (color,k) in (red,3), (blue,{t}), loop over d from 1 to floor({n-2}/(k−1)) and a from 1 to {n-1}−(k−1)d. Count a violation if every a+jd for j=0,...,k−1 has that color. Both counts are zero. These loops exhaust all possibilities. Restricting to shorter intervals preserves avoidance. Existence of a finite threshold follows from the ordinary van der Waerden theorem for two colors and length {t}. Therefore the threshold is at least {n}.'
        exercise=f'Derived exercise. Reflect the coloring by sending x to {n}−x. Why is it still valid? Reflection reverses each progression and preserves its length and absolute step, so a violation would reflect to one in the original coloring.'
    return dict(id=m['id'],url=m['url'],status='proof_draft',statement=statement,evidence=evidence,locator=loc,argument=argument,method=method,hypotheses='Positive step ensures distinct positions. With step zero every point could be repeated to give a forbidden pattern in its own color.',intuition='The threshold requires success for every coloring. A single avoiding coloring pushes the first possible threshold beyond its entire interval.',exercise=exercise)
ledger={}
for k in ('r1074','r1144','r1517'):
    d=R/k
    for i,m in read(d/'manifest.json').items():
        if read(d/'DONE')[i]!='held':continue
        job='history-'+k+('-11' if k=='r1144' else '-2')
        src=d/(job+'.log' if k=='r1144' else job+'-'+i+'.draft')
        assert any(e['job']==job and i in e['ids'] for e in read(R/'jobs.json')[k])
        if k=='r1144':
            a=green(m);change='Coordinator research note based on published bounds or replayed witness'
        elif k=='r1074':
            a=json.loads(src.read_text().replace('\\ ','\\\\ '));change='Escape literal set difference in JSON'
        else:
            a=read(src);assert a['url'] in m['proof_links']
            a['locator']+=' Original proof link: '+a['url'];a['url']=m['url'];change='Restore assigned URL and retain external proof link in locator'
        assert a['id']==i and a['url']==m['url'] and m['source_sha256']==sha(d/'source.lean')
        out=D/(i+'.json')
        write(out,dict(a,original_job=job,source_sha256=m['source_sha256'],reviewed=False,training_eligible=False,split='research_only',recovery=change))
        ledger[i]=dict(module=k,input=str(src),input_sha256=sha(src),output=str(out),sha256=sha(out),change=change)
assert len(ledger)==7
write(D/'ledger.json',ledger)
