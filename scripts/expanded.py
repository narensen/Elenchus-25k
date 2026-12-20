"""Enumerate hypothetical deletions for triage only, before split assignment."""
import gzip, json, re
from collections import Counter
from day1 import DECL, hints

stats = Counter()
targets = set()
sources = set()
with gzip.GzipFile('data/expanded.jsonl.gz', 'wb', mtime=0) as out:
    for row in map(json.loads, gzip.open('data/day1.jsonl.gz')):
        if not row['hypotheses']:
            continue
        sig = ' '.join(row['signature'].split())
        match = DECL.match(sig)
        if not match or any(x in sig for x in ('/-','--','"')):
            continue
        body = sig[match.end():].strip()
        hs = row['hypotheses']
        for i,(name,typ) in enumerate(hs):
            stats['considered'] += 1
            if not re.fullmatch(r"[\w'₀-₉]*",name):
                continue
            pat = r'\(\s*'+re.escape(name)+r'\s*:\s*'+re.escape(typ)+r'\s*\)'
            found = re.search(pat,body)
            if not found:
                continue
            target = ' '.join((body[:found.start()]+' '+body[found.end():]).split())
            if re.search(r"(?<![\w'])"+re.escape(name)+r"(?![\w'])",target):
                continue
            if hints(target) != hs[:i]+hs[i+1:]:
                continue
            assert target != body
            targets.add(target)
            sources.add(row['id'])
            stats['drafts'] += 1
            obj = dict(tier=row['tier'],id=f"{row['id']}-{i}",source_id=row['id'],drop=[name,typ],
                       target_fragment=target,status='unverified',split=None)
            out.write((json.dumps(obj,ensure_ascii=False)+'\n').encode())
print(stats,'sources',len(sources),'distinct fragments',len(targets))
