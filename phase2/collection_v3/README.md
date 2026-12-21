# Offline candidate pool v3

No generation, release or verdict labels. Derived from `phase2/mathlib/registry.jsonl` (pinned Mathlib `58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf`), excluding ALL families in `phase3/b001..b010`, `research/savant_bulk01`, `phase2/collection_v2/reserved.jsonl`, and `phase2/collection_v2/direction_controls.jsonl`. Includes both `tier=multiple` and `tier=single` signature-matched SFT deletions, prioritizing `multiple` over `single` and unreferenced premises over referenced premises.

`phase2/collection_v2/` and `phase2/mathlib/` remain untouched and immutable.

Reproduce from repo root with pinned `~/ElenchusPilot` available:

```sh
python3 scripts/collection_pool_v3.py &&
u_log=$(mktemp) &&
(cd ~/ElenchusPilot && flock /tmp/elen-lean-0 env ELEN_INPUT="$PWD/../.t3/projects/elenchus/phase2/collection_v3/input.tsv" lake env lean "$PWD/../.t3/projects/elenchus/phase2/mathlib/Usage.lean") > "$u_log" &&
python3 scripts/collection_pool_v3.py "$u_log" &&
d_log=$(mktemp) &&
(cd ~/ElenchusPilot && flock /tmp/elen-lean-0 env ELEN_INPUT="$PWD/../.t3/projects/elenchus/phase2/collection_v3/directions.tsv" lake env lean "$PWD/../.t3/projects/elenchus/phase2/collection_v2/Direction.lean") > "$d_log" &&
python3 scripts/collection_pool_v3.py "$u_log" "$d_log" &&
rm -f "$u_log" "$d_log"
```

(Pass the full absolute paths to `input.tsv`, `Usage.lean`, `directions.tsv`, and `Direction.lean`.)
