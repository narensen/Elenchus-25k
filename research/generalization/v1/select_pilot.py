"""Build a research review queue. Nothing produced here is an approved SFT file."""
import collections
import hashlib
import itertools
import json
import os
from pathlib import Path
import re
import subprocess
import unicodedata
from tokenizers import Tokenizer
from freeze import base, root, paths, verify

work = base/'work'
def sha(data):
    return hashlib.sha256(data).hexdigest()
def lines(path):
    return [json.loads(x) for x in path.read_bytes().splitlines()]
def write(name, rows):
    (work/name).write_text(''.join(json.dumps(r,ensure_ascii=False,sort_keys=True)+'\n' for r in rows))

# Zero-based positions in a pinned, hash-checked CNXML extraction. Reserve alternatives at the end.
picks = {
 'rule':[4,5,6,7,8,10,11,18,22,23,26,29,33,43,58,66,67,78,92,111,130,132,153,167,169,171,235,239,240,243,245,305,313,331,339,340,349,351,352,354,353,160,161,159,338,162,163,342,315,201,164,134,115,117,343,344],
 'translation':[0,19,20,25,39,41,48,49,85,88,90,96,100,137,165,242,263,264,319,322,312,324,59,241,97,99,36,109,144,216,225,233,230,310],
 'multi':[1,3,16,21,24,35,46,47,52,54,56,60,71,82,89,106,121,127,129,133,156,170,179,181,206,218,224,229,231,234,275,283,290,291,293,333,336,341,346,347,348,356,357,358,361,362,14,32,42,62,87,93,128,145,149,152,154,164,201,215,221,232,237,255,257,260,261,274,285,289,292,302,304,306,314,320,332,334,345,355]
}
def normalize(s):
    s=unicodedata.normalize('NFKC',s).lower().replace('−','-')
    s=re.sub(r'\\(?:left|right|mkern\d+mu|text|mathrm|big|displaystyle)\b',' ',s)
    return re.findall(r'[a-z]+|\d+(?:\.\d+)?|[=+*/^<>-]',s)
def mask(s):
    return tuple('#' if x[0].isdigit() else '@' if len(x)==1 and x.isalpha() else x for x in normalize(s))
def grams(tokens,n=5):
    return set(zip(*(tokens[i:] for i in range(n))))
def formulas(s):
    for t in re.findall(r'\\\((.+?)\\\)|\$([^$\n]+)\$',s):
        xs=mask(t[0] or t[1])
        if len(xs)>=8 and any(x in xs for x in '=+-/^'):
            yield xs

class Screen:
    def __init__(self):
        self.norm={}
        self.abstract={}
        self.inverted=collections.defaultdict(list)
        self.count={}
        self.math={}
    def add(self,key,text):
        self.norm[tuple(normalize(text))]=key
        self.abstract[mask(text)]=key
        for t in formulas(text):
            self.math[t]=key
        g=grams(mask(text))
        self.count[key]=len(g)
        for t in g:
            self.inverted[t].append(key)
    def check(self,text):
        for d,t in [(self.norm,tuple(normalize(text))),(self.abstract,mask(text))]:
            if t in d:
                return 'text_or_template', d[t]
        for t in formulas(text):
            if t in self.math:
                return 'formula_template', self.math[t]
        g=grams(mask(text))
        hits=collections.Counter(k for t in g for k in self.inverted.get(t,()))
        for k,n in hits.most_common():
            if n>=4 and (n/(len(g)+self.count[k]-n)>=.30 or n/min(len(g),self.count[k])>=.65):
                return 'near_text',k
        return None

def protect(screen):
    sizes={}
    for path in paths:
        key=str(path.relative_to(root))
        if path.name in ('reserved.jsonl','registry.jsonl'):
            # No Mathlib source IDs in either external input. Hash-bind for later family review.
            continue
        if path.suffix=='.lean':
            texts=[path.read_text().split('theorem ')[-1].split(':= by')[0]]
        elif path.suffix=='.data':
            texts=[r['goal'] for r in json.loads(path.read_text())]
        else:
            texts=[]
            for r in lines(path):
                if 'messages' in r:
                    texts.append(r['messages'][1]['content'])
                elif 'lean' in r:
                    texts.append(r['lean']['target'])
                else:
                    texts.append(r.get('question') or r.get('target') or r['problem'])
        sizes[key]=len(texts)
        for i,t in enumerate(texts,1):
            screen.add(f'{key}:{i}',t)
    return sizes

def main():
    verify()
    subprocess.run(['sha256sum','-c','inventory/pools.sha256'],cwd=base,check=True)
    tokenizer_path=Path.home()/'.cache/elenchus/qwen-math/tokenizer.json'
    tok=Tokenizer.from_file(str(tokenizer_path))
    screen=Screen()
    sizes=protect(screen)
    book=lines(work/'book_pool.jsonl')
    gsm=lines(work/'gsm_pool.jsonl')
    render={r['id']:r for r in lines(work/'render.jsonl')}
    raw=(work/'gsm/train.jsonl').read_bytes().splitlines(keepends=True)
    selected=[]
    rejects=[]
    families=set()
    seen=set()
    def take(r,task,source):
        uid=r['id']
        if uid in seen:
            return False
        seen.add(uid)
        def reject(reason,detail=None):
            rejects.append(dict(id=uid,reason=reason,detail=detail))
            return False
        q,a=r['question'],r['solution']
        if source=='book':
            if render[uid]['errors'] or not render[uid]['count']:
                return reject('render')
            if re.search(r'\b(earlier|previous|above|this section|figure|example \d|as before)\b',q+' '+a,re.I):
                return reject('context')
            mid,ex=uid.split('-',1)
            rev='4922e46ebc04326979e19392ccc2384cb8b9076c'
            url=f'https://github.com/openstax/osbooks-college-algebra-bundle/blob/{rev}/modules/{mid}/index.cnxml'
            locator=ex
            family='openstax:'+mid
            license='CC-BY-4.0'
            attribution='OpenStax, Rice University. Precalculus 2e, Jay Abramson et al.'
            notes='CNXML problem and solution, title held separately, MathML converted to LaTeX and whitespace normalized.'
        else:
            original=raw[r['line']-1]
            src=json.loads(original)
            assert (src['question'],src['answer'],sha(original))==(q,a,r['raw_sha256'])
            rev='3101c7d5072418e28b9008a6636bde82a006892c'
            url=f'https://github.com/openai/grade-school-math/blob/{rev}/grade_school_math/data/train.jsonl'
            locator='L'+str(r['line'])
            license='MIT'
            attribution='OpenAI, 2021. GSM8K train.'
            notes='Verbatim train pair with calculator annotations.'
            exprs=re.findall(r'<<([^=]+)=',a)
            signature=';'.join(re.sub(r'[\d.]+','N',s.replace(' ','')) for s in exprs)
            family='gsm:'+sha(signature.encode())[:20]
            if family in families:
                return reject('repeat_arithmetic_structure')
        hit=screen.check(q)
        if hit:
            return reject(*hit)
        response=len(tok.encode(a,add_special_tokens=False).ids)+1
        prompt=len(tok.encode(q,add_special_tokens=False).ids)
        if prompt+response>1450:
            return reject('length')
        selected.append(dict(r,task=task,source=source,source_url=url,revision=rev,locator=locator,
                             split='research_only',review='pending',license=license,attribution=attribution,
                             notes=notes,family=family,assistant_tokens=response,question_tokens=prompt,
                             pair_sha256=sha(json.dumps([q,a],ensure_ascii=False).encode())))
        families.add(family)
        screen.add(uid,q)
        return True
    for task,ids in picks.items():
        target={'rule':40,'translation':20,'multi':40}[task]
        for i in ids:
            if take(book[i],task,'book'):
                target-=1
            if not target:
                break
        if target:
            raise ValueError((task,target))
    # Keep the arithmetic supplement varied and avoid unaudited algebraic prose.
    for task,count in [('translation',20),('multi',80)]:
        groups=collections.defaultdict(list)
        for r in sorted(gsm,key=lambda r:sha(r['id'].encode())):
            if r['task']==task and 3<=r['steps']<=5 and len(r['question'])>=90:
                groups[r['topic']].append(r)
        for group in itertools.zip_longest(*groups.values()):
            for r in group:
                if r and take(r,task,'gsm'):
                    count-=1
                if not count:
                    break
            if not count:
                break
        if count:
            raise ValueError((task,count))
    assert len(selected)==len({r['pair_sha256'] for r in selected})==200
    write('candidates.jsonl',selected)
    write('screened_out.jsonl',rejects)
    stats=dict(candidates=len(selected),families=len(families),approved=0,
               tokenizer_sha256=sha(tokenizer_path.read_bytes()),screened_against=sum(sizes.values()),
               candidate_sha256=sha((work/'candidates.jsonl').read_bytes()),
               tasks=collections.Counter(r['task'] for r in selected),
               rejected=collections.Counter(r['reason'] for r in rejects),
               tokens={s:sum(r['assistant_tokens'] for r in selected if r['source']==s) for s in ['book','gsm']},
               sources=collections.Counter(r['source'] for r in selected),
               math_spans=sum(render[r['id']]['count'] for r in selected if r['source']=='book'))
    (work/'summary.json').write_text(json.dumps(stats,indent=2)+'\n')
    print(stats)

if __name__=='__main__':
    main()
