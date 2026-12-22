# Kimina evaluation queue

Manual queue. No automatic dispatch. Keep training and dataset generation stopped.

Compare the original Kimina 1.5B with the saved proof-focused SFT, multi-view SFT and multi-view SFT + GRPO adapters in reports/kimina/full. The original training budgets differ. Exclude the cancelled partial seed-42 checkpoint.

| Order | Evaluation | State | Next action |
|---|---|---|---|
| 1 | miniF2F validation | Active for base and GRPO | Finish long-context replay, then queue the two SFT arms under identical settings |
| 2 | Learning to Disprove | Queued | Identify the released evaluation split and scoring rules for refutations |
| 3 | ProofNet | Queued | Check Lean version and statement compatibility |
| 4 | Elenchus hypothesis sensitivity | Queued | Separate blind verdict prediction from the existing 84 development items with supplied polarity |
| 5 | MATH-500 | Queued | Freeze answer extraction and mathematical equivalence checks |
| 6 | AIME | Queued | Pin years and remove overlaps with other competitions |
| 7 | GSM8K | Queued | Freeze numeric answer scoring |
| 8 | PutnamBench | Queued | Check Lean targets and resource requirements |
| 9 | LeanDojo | Queued for screening | Select a held-out split and audit Mathlib overlap |
| 10 | Lean Workbook | Queued for screening | Establish whether a suitable independent evaluation split exists |

Before running each entry, pin the source, license, split, and IDs. Check family and statement overlap against training and other evaluations. Record exclusions. Keep prompts, sampling seeds, attempts and token budgets consistent across models within each task. Score every ID, flag verifier interruptions, and replay accepted Lean proofs individually. Report informal answer accuracy separately from Lean acceptance. No evaluation items enter training.
