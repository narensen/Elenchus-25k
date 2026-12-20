"""Local, unpublished development metadata. No rights grant implied."""
import mlcroissant as mc, json,hashlib
from pathlib import Path
p=Path('paper/pilot/claims.jsonl')
fields=[mc.Field(id='claims/'+k,name=k,description=v,data_types=[mc.DataType.TEXT if k!='row' else mc.DataType.INTEGER],source=mc.Source(file_object='source',extract=mc.Extract(column=k))) for k,v in dict(key='Normalized statement SHA-256',domain='Assigned generation domain',target='Lean proposition',verdict='PROVEN or BROKEN',row='One-based row in the supervised release').items()]
meta=mc.Metadata(name='ElenchusPilot',description='Public-development candidate statements for premise sensitivity analysis in Lean 4.37.1. Exposed labels, unsuitable for blind evaluation.',version='0.1.0',distribution=[mc.FileObject(id='source',name=p.name,content_url=p.name,encoding_formats=['application/jsonlines'],sha256=hashlib.sha256(p.read_bytes()).hexdigest())],record_sets=[mc.RecordSet(id='claims',name='claims',description='One record per normalized target.',fields=fields)],data_collection='Synthetic targets generated with OpenCode standard DeepSeek Flash.',data_annotation_protocol='Lean proof or refutation and separate model review. Corrections include parent review.',data_biases='Selected domains, balanced verdict quotas and synthetic shortcuts.',data_limitations='No human quality estimates. Some logically equivalent statements may remain.',data_use_cases='Development diagnostics for Lean proof and disproof.',personal_sensitive_information='No personal information intentionally collected.')
dest=p.with_name('croissant.json')
dest.write_text(json.dumps(meta.to_json(),indent=2)+'\n')
ds=mc.Dataset(str(dest.resolve()))
print(sum(1 for _ in ds.records(record_set='claims')))
