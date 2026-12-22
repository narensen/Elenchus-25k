<p align="center">
  <img src="assets/logo.svg" width="720" alt="Elenchus — Which Hypothesis Mattered? Proof & Refutation Under Premise Deletion">
</p>

<p align="center">
  <strong>Which Hypothesis Mattered?</strong><br>
  Evaluating and training Lean 4 proof and formal refutation under matched premise deletions.
</p>

---

> **Archived learning project.** The pilots did not establish improved general mathematical reasoning. See the [retrospective](paper/RETROSPECTIVE.md) for results, limitations and corrections. Plans and queues are historical.

## Overview

A model that rejects every weakened theorem can look strong on disproof tasks even if it cannot identify *which* assumptions actually matter. **Elenchus** (*ἔλεγχος*, Socratic refutation) studies hypothesis sensitivity in Lean 4 by pairing true theorems with independently presented premise mutations:

- **`PROVEN` (⊢)** — deleting a redundant or replaceable hypothesis preserves provability, certified by a Lean 4 proof of the weakened statement.
- **`BROKEN` (⊥)** — deleting an essential hypothesis admits a formal refutation, certified by a Lean 4 disproof plus a joint existential witness that satisfies the retained premises, violates the removed premise, and falsifies the conclusion.

Each verified claim is paired with structured multi-view supervision (up to 10 tagged angles covering formal certificate, proof/refutation strategy, hypothesis analysis, intuition, textbook exposition, informal-to-Lean translation, conjecture formulation, extension, and—only where genuine—reproducible compiler repair traces and distinct alternative methods).

See [paper/PLAN.md](paper/PLAN.md) for the full study design, evaluation endpoints, and limitations.

---

## Corpus Snapshot

Distinct verified claims are tracked separately from multi-view training rows, development controls, and unverified research drafts.

| Track | Scope | Distinct Claims | PROVEN | BROKEN | Multi-View Rows | Status |
|---|---|---:|---:|---:|---:|---|
| **Core Lean 4** | `dataset/release4_checked` | 1,788 | 910 | 878 | 15,636 | Verified training |
| **Mathlib 4** | `phase3/b001` – `phase3/b009` | 532 | 72 | 460 | 4,256 | Verified training |
| **Combined SFT** | Checked training corpus | **2,320** | **982** | **1,338** | **19,892** | Verified (`6.97M` content tokens) |
| **Dev Controls** | `phase2/bench` (28 families) | 84 | 56 | 28 | — | Development only |
| **Unit Controls** | `paper/pilot` (12 families, 11 filtered) | 36 | 24 | 12 | — | Development only |

- **Long-term target:** 20,000 distinct verified training claims (25,000 stretch goal), aiming for 4,000 mean Inkling content tokens per claim (current cumulative mean: `3,003.07` across 2,320 claims; see [reports/tokens/b009/summary.json](reports/tokens/b009/summary.json)).
- **Quarantined research tracks (excluded from training & certified counts):**
  - Unreviewed Mathlib drafts in `phase3/b010`, `research/savant_bulk01`, and `research/savant_bulk02` (awaiting rewrite and independent verification).
  - Research-only historical problem notes in `research/history_night`, `research/history_recovery`, and `research/history_audit` (3,775 declarations; no Lean verification credit).
  - Unverified discovery indexes in `data/` and `research/sources_v1/`.

---

## Verification Gates

Every training and development claim must clear independent verification before integration:

1. **Schema & Family Hygiene** — exact target, imports, binder fidelity, split isolation (`scripts/family_guard.py`), and elaborated expression overlap checks (`scripts/alpha_check.py`).
2. **Independent Lean 4 Replay** — fresh-process compilation under pinned Lean `v4.37.1` / Mathlib 4 with `#print axioms` restricted strictly to `propext`, `Classical.choice`, and `Quot.sound` (no `sorry`, custom axioms, unsafe escapes, or `native_decide`).
3. **Joint Refutation Witness** — `BROKEN` premise deletions require a single formal witness satisfying all retained assumptions, falsifying the conclusion, and violating the deleted premise. Solver failure never establishes falsity.
4. **Independent Semantic Review** — separate reviewer verification of prose, witnesses, LaTeX formatting, and standalone prompt elaboration, bound by SHA-256 digests.

> **Note:** Local verification scripts assume trusted development inputs. Untrusted model evaluation requires a network-disabled, resource-limited sandbox.

---

## Repository Structure

| Path | Contents |
|---|---|
| [`assets/`](assets/) | Project SVG emblem ([`icon.svg`](assets/icon.svg)) and banner logo ([`logo.svg`](assets/logo.svg)) |
| [`paper/`](paper/) | Study design ([`PLAN.md`](paper/PLAN.md)), development audit ([`README.md`](paper/README.md)), shortcut pilot, and [`EVALUATION_QUEUE.md`](paper/EVALUATION_QUEUE.md) |
| [`dataset/`](dataset/) | Core Lean 4.37.1 development releases (`release4_checked/` is the checked legacy snapshot) |
| [`phase2/`](phase2/) | Matched development benchmark (`bench/`), Mathlib candidate pools (`mathlib/`, `collection_v2/`, `collection_v3/`), and checksums |
| [`phase3/`](phase3/) | Streaming Mathlib 4 batches (`b001`–`b009` closed & verified; `b010` draft-only) |
| [`data/`](data/) | Raw Mathlib discovery inventories and standalone Nat smoke tests ([`data/README.md`](data/README.md)) |
| [`research/`](research/) | Quarantined historical notes, source intake manifests, and draft queues ([`research/README.md`](research/README.md)) |
| [`reports/`](reports/) | Token budgets, KaTeX quality audits, and exploratory local model pilots (see [`reports/kimina/matched/RESULTS.md`](reports/kimina/matched/RESULTS.md)) |
| [`scripts/`](scripts/) | Verification, replay, family-guard, export, token-accounting, and scheduler utilities |
| [`AGENTS.md`](AGENTS.md) / [`HANDOFF.md`](HANDOFF.md) | Operational workflow rules and live checkpoint log |

---

## Quick Checks

Run from the repository root with Python 3.12+ and Lean `v4.37.1` installed:

```bash
# Verify checked legacy training snapshot digest
sha256sum dataset/release4_checked/train.jsonl

# Validate checked legacy dataset structure
python3 scripts/verify_checked4.py

# Check family split hygiene on a Mathlib batch manifest
python3 scripts/family_guard.py phase3/b009/manifest.jsonl

# Recompute token accounting across accepted exports
uv run scripts/token_budget.py /tmp/elenchus-tokens \
  phase3/b003 phase3/b004 phase3/b005 phase3/b006 phase3/b007 phase3/b008 phase3/b009

# Run scheduler and audit unit tests
python3 -B scripts/test_night.py
python3 -B scripts/test_history_audit.py
python3 -B scripts/test_deepseek_audit.py
```

### Ignored Local Artifacts

Model weights (`*.pt`, `*.safetensors`, `*.pkl`, `*.joblib`), raw worker/run logs, local caches (`__pycache__`, `.ruff_cache`), derived SQLite indexes (`research/catalog.sqlite`), isolated concurrency stress tests, and third-party upstream archives (`*.tar.gz`) are intentionally excluded via [`.gitignore`](.gitignore). Instructions to fetch and verify upstream archives from pinned revisions live in [`data/README.md`](data/README.md), [`research/README.md`](research/README.md), and [`research/sources_v1/README.md`](research/sources_v1/README.md).

---

## Exploratory Model Pilots

Local fine-tuning and inference pilots (including Kimina-Prover-Preview-Distill-1.5B experiments on the 84-claim development set and miniF2F validation) are documented under [`reports/kimina/`](reports/kimina/) and summarized in [`reports/kimina/matched/RESULTS.md`](reports/kimina/matched/RESULTS.md). These runs are exploratory diagnostics only and do not constitute official benchmark claims; the unexecuted evaluation backlog is recorded in [`paper/EVALUATION_QUEUE.md`](paper/EVALUATION_QUEUE.md).

---

## Attribution & Rights

Mathlib source excerpts follow the upstream Apache 2.0 license ([`data/LICENSE.mathlib`](data/LICENSE.mathlib)). Third-party repositories referenced in `research/` are pinned by commit/checksum rather than redistributed in Git. Final benchmark licensing and public hosting metadata remain under review prior to external release (see [`paper/PLAN.md`](paper/PLAN.md)).
