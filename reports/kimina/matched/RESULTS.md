# Corrected miniF2F validation results

Earlier batches hit Lean's 100-error cutoff. Discard the original aggregate scores. The corrected runs use -DmaxErrors=100000 and abort on cutoff. Each counted success passed separate Lean replay. The internal development scores were also corrected to 7, 16, 20 and 21 out of 84 for base, proof, multi and GRPO respectively.

| Decoding | Base | SFT + GRPO |
|---|---:|---:|
| Greedy 128 | 75 | 75 |
| Sampled 128 | 64 | 67 |
| Sampled 512 | 75 | 68 |

244 validation statements, one attempt each. Sampled with temperature 0.6 and top-p 0.95. The 512-token continuation uses the original 128-token prefix. The fixed grind tactic solves 77. See corrected_*.replay.json and ctx512_*.replay.json. Each further ctx stage is provisional until its replay file exists. No official benchmark score is claimed.
