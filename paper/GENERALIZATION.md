# Elenchus generalization pilot

## Decision

Test whether a fixed amount of supervision teaches a model to select a method on unfamiliar tasks while preserving its ability to justify claims. Keep the checked Elenchus release immutable. Build any supplement as a separately licensed, independently removable training arm. Do not add supplementary examples to certified conjecture counts.

## Evidence as of Dec 22

The Qwen pack used release4_checked and b001 through b009. The 19,892 rows represent 2,320 distinct target hashes, 982 PROVEN and 1,338 BROKEN. The pack log records 2,855,743 response tokens including terminators. There were 46 repair rows, 1,286 alternative rows, and eight other views per target. Target hashes do not measure independent mathematical families. See [packer](../reports/qwen_math/pack.py) and [training log totals](../reports/qwen_math/pack.log).

On the same 500 problem IDs, 334 correct for both, 107 wrong for both, 26 gains, 33 losses. The two-sided exact paired McNemar test gives p = 0.435 under independent items. One greedy run is inconclusive. Only one regression lacked an extracted box. No evidence yet that adding facts, changing answer format or adding a specific subject would repair the regressions. Treat MATH-500 as exposed monitoring data. Never mine these questions, solutions, or outputs for training.

## First mixture to test

Allocate by supervised assistant tokens using the actual model tokenizer, including end tokens. Fractions are experimental. Match the original 2,855,743-token budget within 1% with complete records. Track input and processed tokens, steps, and wall time too. Use fewer views per claim before dropping target diversity. Preserve verdict balance within domains where feasible. Do not truncate proofs to meet quotas.

| Share | Training task | Select existing material |
|---|---|---|
| 50% | Decide, prove or refute, explain a boundary | Keep one certificate view per checked target if it fits, then sample complementary angles by family. Report exact exposure. |
| 25% | Solve an unlabeled multi-step problem | Existing worked problems mixing algebra, inequalities, counting, probability, number theory, geometry, functions and trigonometry. Hide chapter names and method hints. Keep the derivation and final answer. |
| 10% | Decide when a rule applies | Worked examples covering theorem conditions, zero denominators, signs, domain restrictions, independence, equality cases. Pair legitimate applications with existing exceptions. |
| 10% | Translate between representations | Word problems to equations, diagrams described fully in text to coordinates, recurrences to closed forms, counting to probability. Require an explicit modeling step in the solution. |
| 5% | Diagnose and repair reasoning | Existing erroneous attempts with a located first wrong step and a justified fix. Preserve actual errors. Keep compiler errors distinct from mathematical errors. |

Use one primary task per example. If repair supply is inadequate, move the shortfall to multi-step solutions and report actual shares. Prioritize many unrelated problems over repeated solutions. Use short concept explanations embedded in worked examples. Do not convert raw textbook paragraphs into fabricated dialogue.

## Execution packets for Helium

1. Inventory only. Inspect source metadata, candidate paths, access terms and available train partitions. Candidate pools are [GSM8K train](https://github.com/openai/grade-school-math), [OpenStax Precalculus](https://openstax.org/books/precalculus-2e/pages/chapter-2) worked examples, and [MIT 6.042J](https://ocw.mit.edu/courses/6-042j-mathematics-for-computer-science-fall-2005/) solved exercises. Check rights per edition and asset. Exclude unresolved sources. Reserve [MATH train](https://github.com/hendrycks/math) for a separate same-source experiment. Exclude the full test split.
2. After source clearance, prepare 200 candidate problem IDs in an isolated research directory. Aim for 100 multi-step, 40 rule applications, 40 translations and 20 repairs. Extract intact source pairs using deterministic code. Save source URL, revision, locator, rights basis, hashes, split, family, topic, method, task and extraction notes. No synthetic solutions. Skip incomplete, answer-only and diagram-dependent examples without sufficient text.
3. Freeze the exclusion registry before selection. Protect all benchmark and development items, including held-out source families, translations and related formal statements. Compare normalized text and formulas, near-duplicate n-grams, numeric and variable substitutions, problem provenance and mathematical structure. Check Lean expressions when available. Manually resolve close matches. Keep siblings together. Reject ambiguous overlaps and record reasons. Never treat a new numerical substitution as a new independent family.
4. Require a separate check of source alignment, assumptions, reasoning and answer. Recompute numerical and symbolic results where possible, respecting domains. Review math rendering and token lengths. Reject unsupported steps even when final answers agree. Preserve distinct labels for informal solutions and replayed Lean certificates. Follow project review gates before any training. Helium can extract and count only. No self-approval or export.
5. Report distinct accepted problems, families, topic and method coverage, usable assistant tokens, rejection reasons and source mix. Only then size the remaining collection. No automatic training or benchmark dispatch.

## Experiment and decision rule

Freeze evaluation families before scaling. Use a separate development split to select the mixture. Reserve unseen sources and whole construction families for confirmation. Include an unseen-context test of familiar methods and a harder test requiring composition of methods. Include both valid and invalid theorem applications. Test with no topic or method cue. Keep paired items in separate contexts.

For the low-cost screen reuse the current base and Elenchus checkpoint for context and run one matched mixed SFT arm only after authorization. For attribution compare base, matched Elenchus alone, general alone, and mixed from the same starting weights. Use identical optimization, effective token weighting, seeds, decoding and inference limits across retrained arms. Check microbatch loss weighting in train.py before claiming token matching. If changed, rerun all affected controls. Hold GRPO out of this experiment.

Primary transfer score is macro accuracy across prespecified unseen informal problem families. Separately report fully certified formal family pass@1 under the study plan, invalid outputs, and sampled reasoning quality. Never combine informal and formal scores. Compare against general-only to isolate Elenchus value and Elenchus-only to measure supplement value. Bootstrap paired differences by family. Predeclare a tolerable formal loss and power the study before confirmation. Run a second and third training seed for promising arms. Require reproducible transfer gains and preservation of formal performance before scaling. A win only on same-source questions is insufficient.

## Budget decision, Dec 23 — supersedes the four-arm pilot for now

Collection paused at the user's request for a plan. Reuse the existing base and all-view SFT results. Recommend at most one new run after approval and data clearance. This is an exploratory screen of informal mathematical transfer, with no attribution claim.

- Start a fresh LoRA from the original Qwen2.5-Math-1.5B-Instruct, seed 42. One shuffled pass. Keep existing 1536-token windows and learning rate for comparability. No continued training on the previous adapter, repeat epochs, architecture search or GRPO.
- Use every checked textbook view (angle 6, 327402 response tokens), method (2, 128107), hypothesis analysis (3, 132484), and genuine repair (4, 17178). Total 605171 response tokens across 7006 rows for 2320 targets. Remaining views stay in the original dataset. This intervention targets informal reasoning and does not train complete Lean certificate production.
- Aim for 600000 additional checked response tokens from independent worked problems. Prioritize varied algebra, functions, probability, geometry, counting and multi-step modeling. Keep the source and overlap gates. No MATH train or test, no new synthetic answers, no repetition to reach quota. If insufficient eligible examples, pause before spending GPU time.
- Before training, freeze a new evaluation panel from disjoint sources and problem families, 200 unseen informal problems balanced across five domains, and freeze grader and inference settings. Compare untouched base and mixed model first. Use the existing MATH-500 results only for a secondary retention check, with exactly the same protocol. Continue only if the mixed model gains at least 10 net correct on the 200 new problems and does not lose more than 10 of 500 versus the untouched base on the retention check. These are pragmatic spending thresholds, not statistical significance. Report paired wins and losses with uncertainty. Otherwise stop. No automatic follow-up.
