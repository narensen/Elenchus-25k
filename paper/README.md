# Elenchus development audit

Read [the study design](PLAN.md) first. Run from the repository root on Python 3.12 with uv and Lean 4.37.1 installed.

```bash
uv venv /tmp/elen-ed --python 3.12
uv pip install --python /tmp/elen-ed/bin/python -r paper/requirements.txt
OPENBLAS_NUM_THREADS=1 /tmp/elen-ed/bin/python scripts/ed_pilot.py
/tmp/elen-ed/bin/python scripts/ed_metadata.py
python3 scripts/paired_controls.py
python3 scripts/score_controls.py
python3 scripts/lessons.py
```

The audit regenerates the sampling sheet. Copy it before annotation. The SHA-256 in pilot/metrics.json identifies the training source. Statements are whitespace-normalized and checked against the release manifest. The research lesson export is independent. Its rows are review drafts, with locators in research/lessons/manifest.jsonl. They are not Lean proofs and carry no benchmark scores.

## Pilot results

| Statement-only model | Stratified five-fold | Leave one domain out |
|---|---:|---:|
| Length and punctuation/operator counts | 56.88% | 54.57% |
| Character TF-IDF, 2–5 characters | 54.67% | 54.85% |

These are pooled out-of-fold balanced accuracies from class-balanced logistic regression. The vectorizer or scaler is fit within each fold. Constant predictions give 50%. Random folds can share mathematical families. Holding out a domain also does not guarantee disjoint families. These are descriptive shortcut diagnostics without confidence claims. No LLM performance was measured. In predictions.jsonl 1 means PROVEN and 0 means BROKEN.

pilot/candidate_pairs.jsonl links statement hashes. Use claims.jsonl for their text. These are heuristic matches. In controls.jsonl, 12 families each have a seed and two variant claims. Controls.lean includes 36 decisions, 12 nonvacuity checks and 12 joint counterexamples. For a verdict-only smoke test, pass scripts/score_controls.py a JSONL path with target and verdict per line, with no role or family in model inputs. Missing answers count as failures. Constant predictions score zero complete families.

The local Croissant file describes the development claims only. mlcroissant 1.1.1 read 1,198 records. Publication date, citation and license warnings remain intentionally unresolved. No public dataset identifier or hosting URL has been assigned. Revalidate after changing the release. The public-facing package still needs metadata for prompts, certificates and split records.

## Expanded development snapshot

The expanded export leaves the original study inputs unchanged. Rebuild after an audit update with these commands.

```bash
python3 scripts/export_third.py
python3 scripts/combine_audited.py --batch3
python3 scripts/alpha_check.py --release3
python3 scripts/score_controls.py --release3
```

The export includes only cleared clusters. The overlap check compares elaborated Lean propositions before verdict negation. The flipped minimum control matches integers/int_mm_05. This overlap also affects the original development set. The filtered run excludes all three minimum questions. Use dataset/release3/control_prompts.jsonl for shuffled, target-only prompts and append a predictions file path to the scoring command. The scorer checks the training digest against overlap.json. These 11 families remain exposed development examples. Equivalent reformulations and related constructions can survive expression matching. The scorer measures verdicts only.
