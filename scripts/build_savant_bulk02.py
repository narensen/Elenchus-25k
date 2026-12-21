"""Stage research/savant_bulk02 (500 fresh unused SFT families, 100 five-item shards s0..s99). Draft-only, no dispatch."""
import json
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from family_guard import check_training

V3 = Path("phase2/collection_v3")
OUT = Path("research/savant_bulk02")
TARGET_ROWS = 500
SHARD_SIZE = 5


def read_jsonl(path: Path):
    return [json.loads(l) for l in path.read_text(encoding="utf-8").splitlines() if l.strip()]


def main() -> None:
    shortlist = read_jsonl(V3 / "shortlist.jsonl")
    referenced = read_jsonl(V3 / "referenced_leads.jsonl")

    selected = []
    seen_fams = set()
    seen_ids = set()
    for r in shortlist + referenced:
        fam = r["family"]
        rid = r["id"]
        if fam in seen_fams or rid in seen_ids:
            continue
        selected.append(r)
        seen_fams.add(fam)
        seen_ids.add(rid)
        if len(selected) == TARGET_ROWS:
            break

    if len(selected) < TARGET_ROWS:
        raise RuntimeError(f"Insufficient unused SFT families for bulk02: got {len(selected)} < {TARGET_ROWS}")

    check_training(selected)
    assert len(selected) == TARGET_ROWS
    assert len({r["id"] for r in selected}) == TARGET_ROWS
    assert len({r["family"] for r in selected}) == TARGET_ROWS

    OUT.mkdir(parents=True, exist_ok=True)
    manifest_rows = []
    authorship_rows = []

    for idx, base in enumerate(selected):
        sh_idx = idx // SHARD_SIZE
        shard = f"s{sh_idx}"
        rid = base["id"]
        rec = dict(base)
        if rec.get("mutation_type") == "iff_direction":
            rec.pop("drop", None)
        rec.update(
            shard=shard,
            worker=f"{shard}/solver",
            reviewer=f"{shard}/review",
            outputs=[f"{shard}/solver/{rid}.json", f"{shard}/review/{rid}.json"],
            path_out=f"{shard}/solver/{rid}.json",
            budget="5 min/item excluding locks, one repair",
            assigned_model="opencode-go/subq-savant-1.4-free",
            scope="draft_only",
        )
        manifest_rows.append(rec)
        authorship_rows.append(
            {
                "id": rid,
                "draft_path": f"research/savant_bulk02/{shard}/solver/{rid}.json",
                "provider": "opencode",
                "assigned_model": "opencode-go/subq-savant-1.4-free",
                "task_id": None,
                "scope": "draft_assignment",
                "sealed_sha256": None,
                "required_stages": {
                    "rewrite": "opencode-go/deepseek-v4.1-flash",
                    "independent_review": "opencode-go/deepseek-v4.1-flash",
                },
            }
        )

    n_shards = TARGET_ROWS // SHARD_SIZE
    for sh_idx in range(n_shards):
        sh_dir = OUT / f"s{sh_idx}"
        (sh_dir / "solver" / "sources").mkdir(parents=True, exist_ok=True)
        (sh_dir / "review").mkdir(parents=True, exist_ok=True)
        chunk = manifest_rows[sh_idx * SHARD_SIZE : (sh_idx + 1) * SHARD_SIZE]
        assert len(chunk) == SHARD_SIZE
        (sh_dir / "manifest.jsonl").write_text(
            "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in chunk), encoding="utf-8"
        )

    (OUT / "manifest.jsonl").write_text(
        "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in manifest_rows), encoding="utf-8"
    )
    (OUT / "authorship.jsonl").write_text(
        "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in authorship_rows), encoding="utf-8"
    )
    (OUT / "dispatched_tasks.json").write_text("{}\n", encoding="utf-8")
    (OUT / "require_preflight").write_bytes(b"")

    strata = Counter()
    for r in manifest_rows:
        if r.get("mutation_type") == "iff_direction":
            strata["iff_direction"] += 1
        elif r.get("lean", {}).get("referenced") is False:
            strata[f"preservation:{r.get('tier')}"] += 1
        else:
            strata[f"referenced:{r.get('tier')}"] += 1
    print(f"STAGED research/savant_bulk02: {len(manifest_rows)} rows, {n_shards} shards x {SHARD_SIZE}")
    print(f"strata={dict(sorted(strata.items()))}")


if __name__ == "__main__":
    main()
