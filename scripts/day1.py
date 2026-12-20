"""Conservative lexical inventory. Run from repository root with extracted Mathlib path."""
import gzip, hashlib, json, re, sys
from collections import Counter
from pathlib import Path

REV = '3b556f815b813d7d43e156c4ffc2c07abb413ce0'
DECL = re.compile(r"^(?:(?:protected|private|nonrec|public) )*(?:theorem|lemma)\s+([^\s:({\[]+)", re.M)
SIGNAL = re.compile(r'[=<>≤≥≠∈∉⊆⊂∣∧∨¬↔]|^(?:Monotone|Continuous|Injective|Surjective|Bijective|Is[A-Z]\w*|Finite|Nonempty)\b')
TOK = re.compile(r'/-|-/|--|"')
def mask(s):
    # Keep source offsets stable through nested comments and strings.
    out = list(s)
    i = 0
    while m := TOK.search(s,i):
        i = m.end()
        if m[0] == '-/': continue
        if m[0] == '--':
            i = s.find('\n',i)
            if i < 0: i = len(s)
        elif m[0] == '"':
            while i < len(s):
                c = s[i]
                i += 2 if c == '\\' else 1
                if c == '"': break
        else:
            depth = 1
            while depth and (t := BLOCK.search(s,i)):
                i = t.end()
                depth += 1 if t[0]=='/-' else -1
            if depth: i = len(s)
        out[m.start():i] = re.sub('[^\n]', ' ', s[m.start():i])
    return ''.join(out)

BLOCK = re.compile('/-|-/')
def hints(head):
    stack = []
    found = []
    for i,c in enumerate(head):
        if not stack and c == ':': return found
        if c in '([{⦃':
            if not stack: start = i
            stack.append(c)
        elif c in ')]}⦄':
            if not stack or stack.pop() != '([{⦃'[')]}⦄'.index(c)]: return []
            if stack or c != ')': continue
            names,sep,typ = head[start+1:i].partition(':')
            if not sep or not names.strip(): continue
            for name in names.split():
                if name.startswith('h') or SIGNAL.search(typ.strip()):
                    found.append([name,' '.join(typ.split())])
    return []

def main(root):
    assert root.name == 'mathlib4-'+REV
    old = {(r['path'],r['local_name'],r['line']+r['signature'].split('theorem ')[0].count('\n') if 'theorem ' in r['signature'] else r['line']+r['signature'].split('lemma ')[0].count('\n')):r['id'] for r in map(json.loads,gzip.open('data/seeds.jsonl.gz'))}
    stats = Counter()
    with gzip.GzipFile('data/day1.jsonl.gz','wb',mtime=0) as f:
        for file in sorted((root/'Mathlib').rglob('*.lean')):
            path = file.relative_to(root).as_posix()
            src = file.read_text()
            clean = mask(src)
            for m in DECL.finditer(clean):
                tail,sep,_ = clean[m.end():m.end()+3000].partition(':=')
                if not sep or re.search(r'\n\S|\bwhere\b',tail): continue
                hs = hints(tail)
                if not hs: continue
                line = src.count('\n',0,m.start())+1
                prior = old.get((path,m[1],line))
                uid = prior or hashlib.sha256(f'{REV}:{path}:{line}'.encode()).hexdigest()[:24]
                tier = 'multiple' if len(hs)>1 else 'single'
                stats[tier]+=1
                stats['hints']+=len(hs)
                stats['prior_matches']+=int(bool(prior))
                row = dict(id=uid,revision=REV,path=path,line=line,local_name=m[1],
                           signature=src[m.start():m.end()+len(tail)].rstrip(),
                           hypotheses=hs,tier=tier,status='unverified')
                f.write((json.dumps(row,ensure_ascii=False)+'\n').encode())
    print(stats)
if __name__ == '__main__': main(Path(sys.argv[1]))
