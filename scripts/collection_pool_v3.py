"""Build offline SFT candidate pool v3 excluding b001-b010, savant_bulk01, reserved eval, and v2 controls."""
import gzip
import hashlib
import json
import re
import subprocess
import sys
from collections import Counter, defaultdict
from pathlib import Path

BASE = Path("phase2/mathlib")
V2 = Path("phase2/collection_v2")
OUT = Path("phase2/collection_v3")
LIB = Path.home() / "ElenchusPilot/.lake/packages/mathlib"
PINNED_REV = "58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf"


def read(path: Path):
    with (gzip.open(path, "rt") if path.suffix == ".gz" else path.open()) as f:
        for line in f:
            if line.strip():
                yield json.loads(line)


def norm(s: str) -> str:
    return " ".join(s.split())


def write(name: str, text: str) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    p = OUT / name
    if p.exists():
        assert p.read_text() == text, f"Frozen file changed: {name}"
    else:
        p.write_text(text)


def save(name: str, rows) -> None:
    write(name, "".join(json.dumps(x, ensure_ascii=False) + "\n" for x in rows))


def extract_target(row: dict):
    lean = row.get("lean")
    if isinstance(lean, dict) and lean.get("target"):
        return lean["target"]
    if row.get("target"):
        return row["target"]
    return None


def main() -> None:
    rev = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=LIB, text=True).strip()
    assert rev == PINNED_REV, f"Unexpected Mathlib rev: {rev}"

    registry = {x["source_id"]: x for x in read(BASE / "registry.jsonl")}
    reserve = list(read(V2 / "reserved.jsonl"))
    assert reserve == [x for x in registry.values() if x["split"] == "eval"], "Frozen reserved.jsonl mismatch"

    fam_sources = (
        sorted(Path("phase3").glob("b*/manifest.jsonl"))
        + [
            Path("research/savant_bulk01/manifest.jsonl"),
            V2 / "reserved.jsonl",
            V2 / "direction_controls.jsonl",
        ]
    )
    used = set()
    for p in fam_sources:
        for x in read(p):
            if x.get("family"):
                used.add(x["family"])

    target_sources = (
        sorted(Path("phase3").glob("b*/manifest.jsonl"))
        + [
            Path("research/savant_bulk01/manifest.jsonl"),
            V2 / "direction_controls.jsonl",
        ]
        + sorted(Path("release4_checked").glob("*.jsonl"))
    )
    seen_targets = set()
    for p in target_sources:
        if not p.exists():
            continue
        for x in read(p):
            t = extract_target(x)
            if t:
                seen_targets.add(norm(t))

    sources = {
        x["id"]: x
        for x in read(Path("data/day1.jsonl.gz"))
        if x["id"] in registry
        and registry[x["id"]]["split"] == "sft"
        and registry[x["id"]]["family"] not in used
    }

    files = {}
    pool = {}
    for r in read(Path("data/expanded.jsonl.gz")):
        x = sources.get(r["source_id"])
        if not x or r.get("tier") not in ("multiple", "single"):
            continue
        path = x["path"]
        if not re.fullmatch(r"[a-zA-Z_][\w']*", x["local_name"]):
            continue
        if path not in files:
            fp = LIB / path
            files[path] = norm(fp.read_text()) if fp.exists() else ""
        sig = norm(x["signature"])
        if files[path].count(sig) != 1:
            continue
        if norm(r["target_fragment"]) not in norm(sig.replace("(%s : %s)" % tuple(r["drop"]), "")):
            continue
        pool[r["id"]] = dict(
            r,
            source=x,
            split="sft",
            family=registry[x["id"]]["family"],
            domain=path.split("/")[1],
            installed_revision=rev,
            toolchain="leanprover/lean4:v4.37.1",
        )

    write(
        "input.tsv",
        "".join(
            f"{i}\t{r['source']['path'][:-5].replace('/', '.')}:{r['source']['local_name']}\t{r['drop'][0]}\n"
            for i, r in pool.items()
        ),
    )
    tier_counts = Counter(r["tier"] for r in pool.values())
    fam_counts = len({r["family"] for r in pool.values()})
    print(
        f"pool_v3 input: {len(pool)} SFT leads across {fam_counts} families "
        f"(tiers={dict(tier_counts)}), {len(used)} excluded families, {len(seen_targets)} seen targets"
    )
    if len(sys.argv) == 1:
        return

    from family_guard import check_training

    results = {}
    seen = set()
    for line in Path(sys.argv[1]).read_text().splitlines():
        if not line.strip():
            continue
        if line.startswith("reject "):
            key = line.split()[1]
        else:
            entry = json.loads(line)
            key = entry["id"]
            results[key] = entry
        assert key in pool and key not in seen, f"Unexpected or duplicate usage log key: {key}"
        seen.add(key)
    assert seen == pool.keys(), f"Usage log mismatch: seen={len(seen)} pool={len(pool)}"

    by_domain = defaultdict(list)
    for key, lean in results.items():
        r = pool[key]
        by_domain[r["domain"]].append(dict(r, lean=lean))

    # Prioritize tier=='multiple' over 'single', then unreferenced over referenced.
    # Because rows.pop() removes from the end, reverse=True puts highest priority last.
    for rows in by_domain.values():
        rows.sort(
            key=lambda x: (
                x["tier"] == "single",
                x["lean"]["referenced"],
                hashlib.sha256(x["id"].encode()).hexdigest(),
            ),
            reverse=True,
        )

    chosen = []
    chosen_fams = set(used)
    while any(by_domain.values()):
        for domain in sorted(by_domain):
            rows = by_domain[domain]
            if not rows:
                continue
            r = rows.pop()
            target = norm(r["lean"]["target"])
            if r["family"] in chosen_fams or target in seen_targets:
                continue
            chosen.append(r)
            chosen_fams.add(r["family"])
            seen_targets.add(target)

    check_training(chosen)
    preservation = [r for r in chosen if not r["lean"]["referenced"]]
    referenced = [r for r in chosen if r["lean"]["referenced"]]
    save("preservation_leads.jsonl", preservation)
    save("referenced_leads.jsonl", referenced)
    print(
        f"chosen={len(chosen)} preservation_leads={len(preservation)} "
        f"(tiers={dict(Counter(r['tier'] for r in preservation))}) "
        f"referenced_leads={len(referenced)} "
        f"(tiers={dict(Counter(r['tier'] for r in referenced))})"
    )

    directions = {}
    tsv = []
    for r in referenced:
        if "↔" not in r["lean"]["target"]:
            continue
        src = r["source"]
        side = "mp" if int(r["family"][:8], 16) % 2 else "mpr"
        key = f"{src['id']}-{side}"
        directions[key] = dict(
            id=key,
            source_id=src["id"],
            source=src,
            domain=r["domain"],
            family=r["family"],
            split="sft",
            mutation_type="iff_direction",
            direction=side,
            status="unverified",
            installed_revision=rev,
            toolchain=r["toolchain"],
        )
        tsv.append(f"{key}\t{src['path'][:-5].replace('/', '.')}:{src['local_name']}\t{side}\n")
    write("directions.tsv", "".join(tsv))
    print(f"directions.tsv={len(tsv)}")
    if len(sys.argv) <= 2:
        return

    controls = []
    for line in Path(sys.argv[2]).read_text().splitlines():
        if not line.strip():
            continue
        if line.startswith("reject "):
            directions.pop(line.split()[1])
            continue
        lean = json.loads(line)
        r = directions.pop(lean["id"])
        nt = norm(lean["target"])
        if nt in seen_targets:
            continue
        seen_targets.add(nt)
        controls.append(dict(r, lean=lean))
    assert not directions, f"Unresolved direction keys: {list(directions)[:5]}"
    check_training(controls)
    save("direction_controls.jsonl", controls)
    print(f"direction_controls={len(controls)}")

    positive = preservation + controls
    pos_fams = {r["family"] for r in positive}
    others = [r for r in chosen if r["family"] not in pos_fams]
    shortlist = [x for pair in zip(positive, others) for x in pair]
    assert len(shortlist) == len({r["family"] for r in shortlist}) == 2 * min(len(positive), len(others))
    check_training(shortlist)
    save("shortlist.jsonl", shortlist)
    print(
        f"shortlist={len(shortlist)} (positive={len(positive)}: "
        f"preservation={len(preservation)} + iff_direction={len(controls)}, "
        f"others_pool={len(others)})"
    )


if __name__ == "__main__":
    main()
