# Elenchus source inventory

The compressed JSONL contains excerpts from Lean community Mathlib under Apache 2.0 (LICENSE.mathlib). Each ID hashes revision, source path and one-based starting line. The signature field preserves the matched source excerpt, with trailing whitespace removed. To reproduce from the repository root run

```sh
rev=3b556f815b813d7d43e156c4ffc2c07abb413ce0
curl -fLsS "https://codeload.github.com/leanprover-community/mathlib4/tar.gz/$rev" -o /tmp/elenchus-math.tar.gz
echo 'e39bf34a3f02d9967718bb9818aee581eb9c14dd4f96927f83b00241ee13d521  /tmp/elenchus-math.tar.gz' | sha256sum -c -
tar xzf /tmp/elenchus-math.tar.gz -C /tmp
python3 scripts/collect.py "/tmp/mathlib4-$rev"
```

This is a discovery index only. The heuristic selects two or more explicit parenthesized binder groups with h-prefixed names in short declarations. It misses alternative naming, section hypotheses and complex syntax. It can include non-propositions, commented examples or incomplete signatures. Local names omit namespace context. Never train on these raw records or infer verdicts from them.

Before mutation, recover full elaborated declarations and proof dependencies, check binder types and dependencies, cluster equivalent statements and related families, then freeze split assignments. Keep all descendants in the same split. Log failed attempts and preserve genuine compiler diagnostics. Only independently certified SFT examples may enter training. Reserve evaluation families before synthesis.

## Day 1 expanded inventory

Use day1.jsonl.gz independently of seeds.jsonl.gz. They overlap. The expanded scan matched 22,362 earlier IDs and leaves unmatched legacy records in the original archive. Matching uses declaration line, path and local name. A reused ID can refer to an earlier attribute line in the original inventory.

Run after extracting the pinned archive as above, with the original seeds index present.

```sh
python3 scripts/day1.py "/tmp/mathlib4-$rev"
python3 -B scripts/check_day1.py "/tmp/mathlib4-$rev"
```

The scan masks comments and strings, checks top-level explicit binder groups before the result type, and records [name, type text] pairs for h-prefixed names or selected predicate and relation patterns. A shared binder group can yield multiple names. Data variables, subtypes and functions can still trigger these heuristics. Attributes, local definitions and section variables can affect interpretation. The first assignment token may truncate complex headers.

Of 74,270 unique source IDs across 5,977 files, 29,157 have multiple hints and 45,113 have one. Prioritize the multiple tier for deletion experiments. Single records need separate review for section or implication premises and possible controls. There are 118,666 hints and 73,871 whitespace-normalized signatures. Neither signatures nor IDs establish semantic uniqueness.

The check verifies every excerpt at its pinned location, checks unique IDs and writes day1-review.jsonl with one multiple-hint record per top-level domain, chosen by minimum ID. This 29-item inspection queue is not a held-out evaluation set. No proof, mutation or verdict has been certified.

## Draft deletion inventory

Run `python3 -B scripts/drafts.py` after Day 1. Join source_id to the Day 1 ID. Each draft deletes a single explicit h-prefixed binder, checks remaining hints and rejects visible references to the deleted name. These are provisional text fragments only. They may lack section context or contain non-propositions. No dependencies, proof usage, verdicts or family splits have been certified. Regenerate official mutations after family splitting. Never split by draft ID.

The demo directory illustrates angles 1, 2, 3 and 5 for a natural-number specialization of 038356da42acad4359d9e25b-1. Exclude this family from blind evaluation. The standalone certificate ran with lean +v4.37.1 on the first attempt. There is no error trace. This example is outside the independently audited training set.

## Expanded inventory and standalone smoke tests

Run `python3 -B scripts/expanded.py` then `python3 -B scripts/nat_batch.py`. The expanded inventory supersedes drafts for discovery. All earlier IDs are included. The multiple tier (66,995 deletions) is the primary queue. Single-hint deletions (38,470) may leave no premise. Names need no h prefix. Neither tier has passed elaboration.

The nat directory contains separate experiments on reconstructed Nat statements, with no assumption that Mathlib uses Nat. The script searches values 0 through 4 for a joint witness, tries omega on the reconstructed seed, and uses decide on the witness. It keeps only pairs that recompile together in a fresh Lean 4.37.1 process with permitted axioms. Concatenate code fields in attempt.jsonl in order to reconstruct Check.lean for attempt.log. Failed seed proofs may indicate invalid type substitutions or tactic limitations. Never use these failures as repair examples without a successful repair. checked.jsonl and axioms.log cover the passing subset. The 37 passing pairs have 32 target bodies after renaming variables by first occurrence and ignoring unused binders. They are biased toward elementary false statements. Keep the entire batch out of evaluation and training until semantic review and family grouping.
