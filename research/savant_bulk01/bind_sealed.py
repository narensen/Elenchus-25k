#!/usr/bin/env python3
"""Bind draft_provenance.jsonl for newly sealed savant_bulk01 shards and report queue status."""
import hashlib
import json
import re
import sys
from pathlib import Path

BASE = Path(__file__).resolve().parent
RETIRED = {f"s{n}" for n in range(21, 30)}
TASK_MAP_PATH = BASE / "dispatched_tasks.json"
AUTHORSHIP_PATH = BASE / "authorship.jsonl"
B010_SOLVED = 57
B010_UNSOLVED = 3
REVIEW_THRESHOLD = 1000


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def shard_sort_key(name: str):
    m = re.fullmatch(r"s(\d+)part(\d+)", name)
    if m:
        return (int(m.group(1)), int(m.group(2)))
    m = re.fullmatch(r"s(\d+)", name)
    if m:
        return (int(m.group(1)), -1)
    return (9999, 9999, name)


def main() -> int:
    task_map = json.loads(TASK_MAP_PATH.read_text(encoding="utf-8"))
    auth_by_id = {}
    for line in AUTHORSHIP_PATH.read_text(encoding="utf-8").splitlines():
        if line.strip():
            row = json.loads(line)
            auth_by_id[row["id"]] = row

    active_dirs = sorted(
        (
            p
            for p in BASE.iterdir()
            if p.is_dir() and p.name not in RETIRED and (p / "manifest.jsonl").exists()
        ),
        key=lambda p: shard_sort_key(p.name),
    )

    newly_bound = []
    errors = []

    for sh_dir in active_dirs:
        done_path = sh_dir / "solver/DONE"
        prov_path = sh_dir / "draft_provenance.jsonl"
        if not done_path.exists():
            continue
        if prov_path.exists():
            shard = sh_dir.name
            done_map = json.loads(done_path.read_text(encoding="utf-8"))
            prov_rows = [
                json.loads(l)
                for l in prov_path.read_text(encoding="utf-8").splitlines()
                if l.strip()
            ]
            man_rows = [
                json.loads(l)
                for l in (sh_dir / "manifest.jsonl").read_text(encoding="utf-8").splitlines()
                if l.strip()
            ]
            if len(prov_rows) != len(man_rows) or {r["id"] for r in prov_rows} != set(done_map.keys()):
                errors.append(f"STALE_PROVENANCE {shard}: row/id set drift vs DONE/manifest")
                continue
            for r in prov_rows:
                mid = r["id"]
                fp = sh_dir / "solver" / f"{mid}.json"
                if not fp.exists():
                    errors.append(f"STALE_PROVENANCE {shard}: missing {mid}.json")
                    break
                h = sha256_bytes(fp.read_bytes())
                if done_map.get(mid) != h or r.get("sealed_sha256") != h:
                    errors.append(
                        f"STALE_PROVENANCE {shard}: hash drift for {mid} "
                        f"(prov={r.get('sealed_sha256')}, DONE={done_map.get(mid)}, file={h})"
                    )
                    break
                sp = sh_dir / "solver/sources" / f"{mid}.txt"
                sh = sha256_bytes(sp.read_bytes()) if sp.exists() else None
                if r.get("source_sha256") != sh:
                    errors.append(
                        f"STALE_PROVENANCE {shard}: source hash drift for {mid} "
                        f"(prov={r.get('source_sha256')}, disk={sh})"
                    )
                    break
            continue
        shard = sh_dir.name
        if shard not in task_map:
            errors.append(f"No entry in dispatched_tasks.json for sealed shard {shard}")
            continue

        man_rows = [
            json.loads(l)
            for l in (sh_dir / "manifest.jsonl").read_text(encoding="utf-8").splitlines()
            if l.strip()
        ]
        man_ids = [r["id"] for r in man_rows]
        if len(man_ids) != len(set(man_ids)):
            errors.append(f"{shard}: duplicate IDs in manifest.jsonl")
            continue

        done_map = json.loads(done_path.read_text(encoding="utf-8"))
        if set(done_map.keys()) != set(man_ids) or len(done_map) != len(man_ids):
            missing = sorted(set(man_ids) - set(done_map))
            extra = sorted(set(done_map) - set(man_ids))
            errors.append(f"{shard}: DONE mismatch missing={missing} extra={extra}")
            continue

        out_lines = []
        vc = {"BROKEN": 0, "PROVEN": 0, "UNSOLVED": 0}
        src_miss = 0
        target_mismatches = []
        shard_ok = True

        for m in man_rows:
            mid = m["id"]
            fp = sh_dir / "solver" / f"{mid}.json"
            if not fp.exists():
                errors.append(f"{shard}: missing solver file {mid}.json")
                shard_ok = False
                break
            raw = fp.read_bytes()
            h = sha256_bytes(raw)
            if done_map[mid] != h:
                errors.append(f"{shard}: sha256 mismatch for {mid}: DONE={done_map[mid]} file={h}")
                shard_ok = False
                break
            rec = json.loads(raw)
            verdict = rec.get("verdict")
            if rec.get("id") != mid or verdict not in vc:
                errors.append(f"{shard}: invalid record {mid}: id={rec.get('id')} verdict={verdict}")
                shard_ok = False
                break
            vc[verdict] += 1
            if verdict in ("BROKEN", "PROVEN") and rec.get("target") != m["lean"]["target"]:
                target_mismatches.append(mid)
            src_path = sh_dir / "solver/sources" / f"{mid}.txt"
            if src_path.exists():
                src_hash = sha256_bytes(src_path.read_bytes())
            else:
                src_hash = None
                src_miss += 1
            draft_path = f"research/savant_bulk01/{shard}/solver/{mid}.json"
            entry = {
                "id": mid,
                "draft_path": draft_path,
                "provider": "opencode",
                "assigned_model": "opencode-go/subq-savant-1.4-free",
                "task_id": task_map[shard],
                "scope": "draft_assignment",
                "sealed_sha256": h,
                "required_stages": {
                    "rewrite": "opencode-go/deepseek-v4.1-flash",
                    "independent_review": "opencode-go/deepseek-v4.1-flash",
                },
                "verdict": verdict,
                "source_sha256": src_hash,
                "stage": "draft_only" if verdict in ("BROKEN", "PROVEN") else "unsolved_backlog",
            }
            orig_path = auth_by_id[mid]["draft_path"]
            if draft_path != orig_path:
                entry["original_draft_path"] = orig_path
            out_lines.append(json.dumps(entry))

        if not shard_ok:
            continue

        payload = ("\n".join(out_lines) + "\n").encode("utf-8")
        prov_path.write_bytes(payload)
        newly_bound.append(shard)
        print(
            f"BOUND {shard:10s} n={len(man_rows):2d} B={vc['BROKEN']:2d} P={vc['PROVEN']:2d} "
            f"U={vc['UNSOLVED']:2d} src_miss={src_miss:2d} target_mismatch={len(target_mismatches)} "
            f"prov_sha256={sha256_bytes(payload)} done_sha256={sha256_bytes(done_path.read_bytes())}"
        )
        if target_mismatches:
            print(f"  TARGET_MISMATCH_IDS {shard}: {target_mismatches}")

    if errors:
        print("ERRORS:")
        for e in errors:
            print(" ", e)
        return 1

    print(f"Newly bound: {newly_bound}")

    sB = sP = sU = sN = sSh = sSM = 0
    iB = iP = iU = iF = iSh = 0
    undispatched = []
    for sh_dir in active_dirs:
        name = sh_dir.name
        if name not in task_map:
            undispatched.append(name)
        sol_dir = sh_dir / "solver"
        sols = sorted(sol_dir.glob("*.json")) if sol_dir.exists() else []
        vc = {"BROKEN": 0, "PROVEN": 0, "UNSOLVED": 0}
        sm = 0
        for fp in sols:
            try:
                v = json.loads(fp.read_text(encoding="utf-8")).get("verdict")
            except Exception:
                v = None
            if v in vc:
                vc[v] += 1
            if not (sol_dir / "sources" / f"{fp.stem}.txt").exists():
                sm += 1
        if (sol_dir / "DONE").exists():
            sSh += 1
            sN += len(sols)
            sB += vc["BROKEN"]
            sP += vc["PROVEN"]
            sU += vc["UNSOLVED"]
            sSM += sm
        elif sols:
            iSh += 1
            iF += len(sols)
            iB += vc["BROKEN"]
            iP += vc["PROVEN"]
            iU += vc["UNSOLVED"]

    print(f"bulk01 sealed ({sSh} shards, {sN} rows): B={sB} P={sP} solved={sB+sP} U={sU} src_miss={sSM}")
    print(f"bulk01 in-progress ({iSh} shards, {iF} files): B={iB} P={iP} solved={iB+iP} U={iU}")
    print(f"b010 sealed (draft-only): solved={B010_SOLVED} U={B010_UNSOLVED}")
    print(f"b010 + bulk01 sealed solved: {B010_SOLVED + sB + sP} (threshold={REVIEW_THRESHOLD})")
    print(f"b010 + bulk01 all on-disk solved: {B010_SOLVED + sB + sP + iB + iP} (threshold={REVIEW_THRESHOLD})")
    print(f"Undispatched ({len(undispatched)}): {undispatched}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
