"""One-shot reconciliation after solver completion. Exit 1 for missing reviews, 2 for invalid inputs."""
import hashlib,json,sys
from pathlib import Path
def check(p):
    ids=[json.loads(line)['id'] for line in (p/'manifest.jsonl').read_text().splitlines()]
    done=json.loads((p/'solver/DONE').read_text())
    if not ids or len(set(ids))!=len(ids) or set(ids)!=set(done):
        raise ValueError('Assignment mismatch')
    missing=[]
    for i in ids:
        raw=(p/'solver'/f'{i}.json').read_bytes()
        if json.loads(raw)['id']!=i or hashlib.sha256(raw).hexdigest()!=done[i]:
            raise ValueError(f'Solver mismatch {i}')
        f=p/'review'/f'{i}.json'
        if not f.exists():
            missing.append(i)
            continue
        r=json.loads(f.read_text())
        if r['id']!=i or r['sha256']!=done[i] or r['status'] not in ('pass','corrected','quarantine') or not r['reason'].strip():
            raise ValueError(f'Review mismatch {i}')
    return missing
if __name__=='__main__':
    try:
        missing=check(Path(sys.argv[1]))
    except (OSError,ValueError,KeyError,TypeError) as e:
        print(e,file=sys.stderr)
        sys.exit(2)
    print(json.dumps(dict(missing=missing)))
    sys.exit(int(bool(missing)))
