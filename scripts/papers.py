"""Fetch bibliographic metadata only. Keep the full citation queue on partial API responses."""
import gzip,json,time,urllib.request,xml.etree.ElementTree as ET
from pathlib import Path
root=Path('research/index')
ids=[r['id'] for r in map(json.loads,gzip.open(root/'citations.jsonl.gz'))]
rows={}
for i in range(0,len(ids),50):
    if i: time.sleep(3.2)
    batch=ids[i:i+50]
    url='https://export.arxiv.org/api/query?max_results=50&id_list='+','.join(batch)
    try:
        with urllib.request.urlopen(url,timeout=20) as f:
            doc=ET.parse(f)
        for e in doc.findall('{*}entry'):
            key=e.findtext('{*}id').split('/')[-1].split('v')[0]
            if key not in batch: continue
            rows[key]=dict(id=key,title=' '.join(e.findtext('{*}title').split()),authors=[a.text for a in e.findall('{*}author/{*}name')],published=e.findtext('{*}published'),updated=e.findtext('{*}updated'),doi=e.findtext('{*}doi'),journal=e.findtext('{*}journal_ref'),url='https://arxiv.org/abs/'+key)
    except Exception as exc:
        print(i,exc,flush=True)
    print(len(rows),flush=True)
if set(rows) != set(ids):
    raise SystemExit("Incomplete response. Preserved previous bibliography.")
if rows:
    (root/'papers.jsonl').write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in sorted(rows.values(),key=lambda x:x['id'])))
