"""Verify all available local exclusion and training snapshots before selecting candidates."""
import hashlib
from pathlib import Path

base = Path(__file__).resolve().parent
root = base.parents[2]
paths = [base/'work/gsm/test.jsonl'] + [root/f for f in [
    'reports/qwen_math/test.jsonl','reports/kimina/full/test.data','phase2/bench/prompts.jsonl',
    'paper/pilot/controls.jsonl','dataset/release3/control_prompts.jsonl',
    'phase2/collection_v2/reserved.jsonl','phase2/mathlib/registry.jsonl',
    'phase2/collection_v2/direction_controls.jsonl','phase2/collection_v3/direction_controls.jsonl',
    'dataset/release4_checked/train.jsonl',*[f'phase3/b{i:03}/train.jsonl' for i in range(1,10)]]]
valid = sorted((root/'reports/kimina/matched/Valid').glob('*.lean'))
if len(valid)!=244:
    raise ValueError('missing miniF2F assets')
paths += valid
def verify():
    target = base/'inventory/exclusions.sha256'
    registry = ''.join(f'{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.relative_to(root)}\n' for p in paths)
    if __name__=='__main__' and not target.exists():
        target.write_text(registry)
    if target.read_text()!=registry:
        raise ValueError('changed exclusion set')
if __name__=='__main__':
    verify()
