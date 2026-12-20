# Offline candidate pool

No generation, release or verdict labels. The input is derived from the existing split registry and excludes b001–b008 families. The evaluation reserve contains registry metadata only. SFT family selection requires a unique matching source signature in the pinned checkout. Lean checks that the named premise is propositional and removable, then scans for syntactic use. Reference detection can miss indirect dependencies and does not establish necessity.

Reproduce from the project root with the pinned Lean workspace available. Outputs are immutable. The scan log is temporary.

```sh
python3 scripts/collection_pool.py
root="$PWD"
log=$(mktemp)
(cd ~/ElenchusPilot && ELEN_INPUT="$root/phase2/collection_v2/input.tsv" lake env lean "$root/phase2/mathlib/Usage.lean") > "$log" &&
python3 scripts/collection_pool.py "$log"
```

Select one candidate per family. Prefer unreferenced premises within each family and interleave domains. Before assignment exclude any family already assigned since this snapshot. Require independent proof, prompt, provenance, mathematical and leakage checks even when the scan succeeds.

Run this after the scan above to reproduce the optional equivalence controls and interleaved shortlist.

```sh
dirs=$(mktemp)
(cd ~/ElenchusPilot && ELEN_INPUT="$root/phase2/collection_v2/directions.tsv" lake env lean "$root/phase2/collection_v2/Direction.lean") > "$dirs" &&
python3 scripts/collection_pool.py "$log" "$dirs"
```

The shortlist alternates proof-oriented leads and ordinary deletions. Direction controls replace their same-family deletion siblings. Do not concatenate these files. Use the direction-specific branch of replay_mathlib.py for iff_direction. Require independent derivations without directly applying the source equivalence or its aliases. Review proof dependencies. Keep controls out of deletion scores and blind tests. The cap set and sensitivity lessons in research/lessons_pending are drafts, never inputs to this shortlist.
