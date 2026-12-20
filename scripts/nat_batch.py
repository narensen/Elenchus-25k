"""Check standalone Nat analogues. Never infer the original Mathlib instance."""
import gzip, itertools, json, re, subprocess, tempfile
from pathlib import Path

def relation(s):
    m = re.fullmatch(r'([a-z0-9 +*-]+) (≤|<|=|≠|≥|>) ([a-z0-9 +*-]+)',s)
    if not m: raise ValueError
    a,op,b = m.groups()
    def term(t):
        parts = t.split()
        if len(parts) not in (1,3) or len(parts)==3 and parts[1] not in ('+','-','*'):
            raise ValueError
        if not all(re.fullmatch('[a-z]|[0-9]',p) for p in parts[::2]): raise ValueError
        def calc(d):
            x,y = [d.get(p,p) for p in (parts[0],parts[-1])]
            x,y = int(x),int(y)
            return x if len(parts)==1 else {'+':x+y,'-':max(x-y,0),'*':x*y}[parts[1]]
        return calc
    left,right = term(a),term(b)
    def test(d):
        x,y = left(d),right(d)
        return {'≤':x<=y,'<':x<y,'=':x==y,'≠':x!=y,'≥':x>=y,'>':x>y}[op]
    return test

def candidates():
    seen = set()
    for r in map(json.loads,gzip.open('data/expanded.jsonl.gz')):
        drop = r['drop'][1]
        s = re.sub(r'[({][a-z ]+ : (?:ℕ|Nat)[})]','',r['target_fragment']).strip()
        hs = []
        while m := re.match(r"\([\w']+ : ([^()]+)\)\s*",s):
            hs.append(m[1])
            s = s[m.end():]
        if not s.startswith(':'): continue
        c = s[1:].strip()
        try: loss,goal,*rest = map(relation,[drop,c]+hs)
        except ValueError: continue
        vs = sorted(set(re.findall('[a-z]', ' '.join([drop,c]+hs))))
        if not 1<=len(vs)<=4 or (tuple(hs),c) in seen: continue
        for vals in itertools.product(range(5),repeat=len(vs)):
            d = dict(zip(vs,vals))
            if not loss(d) and not goal(d) and all(h(d) for h in rest): break
        else: continue
        seen.add((tuple(hs),c))
        bind = ' '.join(vs)+' : Nat, '
        original = '∀ '+bind+' → '.join([drop]+hs+[c])
        target = '∀ '+bind+' → '.join(hs+[c])
        cert = '∃ '+bind+' ∧ '.join(hs+[f'¬ ({c})',f'¬ ({drop})'])
        uid = 'n'+str(len(seen))
        code = f'theorem {uid}_seed : {original} := by\n  intros\n  omega\n'
        code += f'theorem {uid}_cert : {cert} := by\n  exact ⟨'+', '.join(map(str,vals))+', by decide⟩\n'
        code += f'#print axioms {uid}_seed\n#print axioms {uid}_cert\n'
        yield dict(draft=r['id'],name=uid,target=target,witness=d,code=code)

def check(rows):
    with tempfile.TemporaryDirectory() as tmp:
        Path(tmp,'Check.lean').write_text(''.join(r['code'] for r in rows))
        return subprocess.run(['lean','+v4.37.1','Check.lean'],cwd=tmp,capture_output=True,text=True,timeout=120)

rows = list(candidates())
print(len(rows),flush=True)
output = Path('data/nat')
output.mkdir(exist_ok=True)
result = check(rows)
log = result.stdout+result.stderr
(output/'attempt.log').write_text(log)
(output/'attempt.jsonl').write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows))
bad = {int(i) for i in re.findall(r'Check.lean:(\d+):\d+: error',log)}
keep = []
start = 1
for r in rows:
    end = start+r['code'].count('\n')
    if not bad.intersection(range(start,end)): keep.append(r)
    start = end
assert keep
res = check(keep)
assert res.returncode==0, res.stdout[:500]
for r in keep:
    for suffix in ('_seed','_cert'):
        line = next(x for x in res.stdout.splitlines() if x.startswith("'"+r['name']+suffix+"'"))
        if 'does not depend on any axioms' not in line:
            assert set(line.split('[')[1].rstrip(']').split(', ')) <= {'propext','Classical.choice','Quot.sound'},line
(output/'checked.jsonl').write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in keep))
(output/'axioms.log').write_text(res.stdout)
print(len(keep))
