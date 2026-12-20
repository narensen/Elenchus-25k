"""Fail closed for Mathlib training queues outside the frozen split."""
import json
from pathlib import Path
from functools import lru_cache

@lru_cache(maxsize=1)
def registry():
    with open('phase2/mathlib/registry.jsonl') as f:
        index = {r['source_id']: r for r in map(json.loads, f)}
    with open('phase2/collection_v2/reserved.jsonl') as f:
        frozen = list(map(json.loads, f))
    if frozen != [r for r in index.values() if r['split']=='eval']:
        raise ValueError('Frozen evaluation registry changed')
    return index, {r['family'] for r in frozen}

def check_training(rows):
    index, reserved = registry()
    for r in rows:
        original = index[r['source_id']]
        if (r['family'] in reserved or r['family'] != original['family']
                or r['split'] != 'sft' or original['split'] != 'sft'
                or r['source']['id'] != r['source_id']
                or r['source']['path'] != original['path']):
            raise ValueError(f"Training family or source mismatch for {r['id']}")

if __name__ == '__main__':
    import sys
    for path in sys.argv[1:]:
        check_training(map(json.loads, Path(path).read_text().splitlines()))
