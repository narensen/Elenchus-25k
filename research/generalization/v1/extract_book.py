"""Extract self-contained Precalculus 2e examples. Only use MathML conversions recognized by pandoc."""
import collections
import sys
import hashlib
import json
from pathlib import Path
import re
import subprocess
import xml.etree.ElementTree as ET

work = Path(__file__).resolve().parent / 'work'
book = work / 'book'
tag = lambda e: e.tag.split('}')[-1]
counts = collections.Counter()
pairs = []
maths = {}
algebra = '--extra-algebra' in sys.argv
collection = book/'collections/precalculus-2e.collection.xml'
output = work/'book_pool.jsonl'
skip = set()
if algebra:
    skip = {m.attrib['document'] for m in ET.parse(collection).iterfind('.//{*}module')}
    collection = book/'collections/algebra-and-trigonometry-2e.collection.xml'
    output = work.parent/'advanced/work/algebra.jsonl'
for module in ET.parse(collection).iterfind('.//{*}module'):
    if module.attrib['document'] in skip:
        continue
    mid = module.attrib['document']
    path = book/'modules'/mid/'index.cnxml'
    doc = ET.parse(path)
    for ex in doc.iterfind('.//{*}example/{*}exercise'):
        q, a = ex.find('{*}problem'), ex.find('{*}solution')
        if q is None or a is None:
            counts['incomplete'] += 1
            continue
        if any(tag(e) in {'footnote','link','figure','image','media','table','sup','sub','mmultiscripts'}
               for part in (q,a) for e in part.iter()):
            counts['asset_or_unsupported'] += 1
            continue
        for part in (q,a):
            for e in part.iterfind('.//{*}math'):
                tail, e.tail = e.tail, None
                m = ET.tostring(e, encoding='unicode').replace('ns0:', '').replace('xmlns:ns0=', 'xmlns=')
                e.tail = tail
                maths[e] = m
        pairs.append((mid, doc.findtext('{*}title'), ex.get('id'), q, a, hashlib.sha256(path.read_bytes()).hexdigest()))

html = ''.join(f'<p>eq{i} '+m+'</p>' for i,m in enumerate(maths.values()))
blocks = json.loads(subprocess.check_output(['pandoc','-f','html','-t','json'],input=html.encode(),
                                            stderr=(output.parent/'pandoc.log').open('w')))['blocks']
converted = {}
for i,(e, block) in enumerate(zip(maths, blocks, strict=True)):
    assert block['c'][0]['c']==f'eq{i}'
    spans = block['c'][2:]
    if len(spans)==1 and spans[0]['t']=='Math':
        tex = re.sub(r'\\mspace\{(-?[\d.]+mu)\}', r'\\mkern\1 ', spans[0]['c'][1])
        converted[e] = re.sub(r'\s+', ' ', tex).strip()

def render(e):
    if tag(e)=='math':
        return r' \(' + converted[e] + r'\) '
    if tag(e)=='title':
        return ''
    s = (e.text or '') + ''.join(render(c)+(c.tail or '') for c in e)
    return s+'\n' if tag(e) in {'para','equation','item','newline'} else s

with output.open('w') as f:
    for mid, topic, key, q, a, digest in pairs:
        try:
            question, solution = [re.sub(r'\s+',' ',render(x)).strip() for x in (q,a)]
        except KeyError:
            counts['unsupported_math'] += 1
            continue
        if not key or not question or len(solution)<90:
            counts['short_or_no_id'] += 1
            continue
        row = dict(id=mid+'-'+key, topic=topic, method=q.findtext('{*}title') or topic,
                   question=question, solution=solution, raw_sha256=digest)
        f.write(json.dumps(row,ensure_ascii=False)+'\n')
        counts['pool'] += 1
print(counts)
