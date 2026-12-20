# Elenchus | Which hypothesis mattered?

**Working title** — Which Hypothesis Mattered? Evaluating Proof and Refutation Under Matched Premise Deletions in Lean 4

**Decision as of 19 December 2026.** Target NeurIPS 2027 Evaluations & Datasets with an evaluation study and reusable dataset. No 2027 call was located. All dates below are internal. Recheck track name, deadlines, anonymity, hosting, licensing, format and metadata against the official call when published. Use the [2026 call](https://neurips.cc/Conferences/2026/CallForEvaluationsDatasets) and [review criteria](https://neurips.cc/Conferences/2026/EvaluationsDatasetsReviewerGuidelines) as provisional guidance.

## Draft abstract

A model that rejects every weakened theorem can look strong on disproof tasks even if it cannot identify which assumptions matter. We propose evaluating a true Lean theorem alongside two independently presented variants. Deleting one premise preserves provability, while deleting a different premise admits a counterexample. We measure whether models produce valid certificates for all three. An exploratory text join on 1,198 exposed development statements yielded 148 candidate deletion links. Only one retained a true verdict. We constructed 12 balanced arithmetic families and verified their 36 certificates in Lean. These diagnostics motivate a prospective evaluation of model rankings, shortcut sensitivity and transfer to unseen families. The model comparisons remain to be run.

## Core experiment

1. Construct a seed with at least two independently removable premises. Require a proof of the seed, a proof after deleting a redundant premise, and a witness satisfying retained premises, violating the deleted premise and falsifying the conclusion for the other deletion. Verify a joint existential for the false case. Reject ill-typed deletions, premise dependencies and inconsistent seed premises. Check examples for nonvacuity. A hypothesis used by a proof may still be redundant.
2. Randomize premise positions. Balance length, typeclass context, operator counts and proof difficulty between retained and flipped cases. Include irrelevant, implied and mathematically useful but replaceable assumptions. Avoid a corpus where the syntactically stronger inequality always wins. Add controls with two redundant or two essential premises to test pair guessing. Show each prompt in a fresh context, without family identifiers, names, comments, metadata, proofs or neighboring variants.
3. Freeze clusters before generation. Join source declaration, aliases, normalized binder structure, close statement matches and shared paper or construction. Audit nearest neighbors across partitions manually. All descendants, repairs and translations inherit their split. Existing release and controls are exposed development data. Commission fresh independent test families. Hold out entire source families for GRPO too. Keep a separate challenging set outside the generated templates.
4. Primary endpoint is the fraction of families with all three independently certified at pass@1. Report marginal pass@1 per role, paired deletion success, pass@8, balanced verdict accuracy, invalid output, timeout and refusal rates. Run a single-premise deletion heuristic, majority and surface baselines, then at least three distinct model families including a Lean specialist and a generalist. Freeze model versions, prompt template, imports, budgets and decoding before testing. Separate one-shot from Lean-feedback tracks. Compare rankings to ordinary per-item scoring. A null ranking difference is reportable.
5. Verify untrusted submissions in a network-disabled, resource-limited sandbox with immutable declarations, kernel replay, axiom allowlist and independent statement comparison. The existing local compiler scripts are for trusted development only. Require correct target and verdict. Score an incorrect or missing certificate as zero. Test rejection of changed types, hidden hypotheses, sorry, custom axioms and altered definitions. Publish a failure taxonomy.
6. Resample independent source clusters jointly across models for paired 95% intervals (10,000 bootstrap draws). Report domain macro averages and per-model differences. Estimate power on separate development data before freezing final test size. A planning target of 400 independent families gives about ±5 percentage points worst-case for one proportion under independence, not a guarantee for paired differences or correlated families.
7. Secondary training experiment only after benchmark freeze. Compare base, proof-only with matched unique problems, proof-only with matched training tokens, multi-view and multi-view plus repair. Hold compute, inference budgets and seeds constant. Keep research sketches separate and ablate them. Report actual exposure by angle. Any GRPO overlap study uses a separate split. Do not claim learning gains from the current data alone.

## Evidence and gaps

The first two batches are synthetic, primarily core Lean. They do not establish performance on research mathematics. Of 1,198 targets, 616 have proofs and 582 have refutations. Each has four core views. Only 26 include replayable compiler failures. Reproduction of a diagnostic does not by itself establish that it was a natural first failure. Data generation and much of the audit used the same model family. No human reliability estimate exists. The original Mathlib draft inventory is a separate asset with no automatic attribution to these rows.

The text join counts links, not independently sampled families. It does not establish actual mutation history, definitional equivalence or provenance. Discovering 147 false vs one true variant is a warning about evaluation design. It is not a claim about arbitrary Lean mutations. The 12 new arithmetic controls are intentionally simple unit tests and are excluded from blind evaluation. The verdict scorer cannot certify submitted proofs.

## Work plan

| Internal window | Deliverable and exit criterion |
|---|---|
| Dec 19–22 | Freeze the development snapshot and run leakage baselines. Inspect all candidate links. Mark aliases, overlapping domains and synthetic families. |
| Dec 23–28 | Expand the matched design to 50 development families across five domains. Verify both deletion directions and nonvacuity. Record rejected seeds and causes. |
| Dec 29–Jan 7 | Run a blinded pilot, measure grader failure modes and estimate sample size. Arrange independent expert annotation and source permissions. Increase volume only after those checks. |
| January | Build isolated scorer, add adversarial grader tests, freeze split registry and model protocol. Prepare a versioned anonymous mirror after rights review. |
| February | Collect fresh held-out families with separate authors and run fixed-budget evaluations. Reserve genuinely independent examples for replication. |
| March | Complete human audit, external replication, uncertainty analysis and error study. Draft main results and limitations even if the central hypothesis fails. |
| Before submission | Recheck 2027 rules. Test anonymous downloads, executable code and metadata from a clean environment. Finalize rights, attribution, citation, license, checklist and maintenance owner. |

## Human review and rights

Two reviewers with Lean proficiency independently solve or classify each sampled target before viewing the model response. Then check every linked explanation and witness against the proposition. Rate correct, minor, major or uncertain. Record reasons and resolve disagreements with a third reviewer. Report raw agreement, weighted error by stratum, confidence intervals, compensation, recruitment, consent and any required ethics review. The 120-row sheet samples five per domain and verdict. It contains no labels. Supply the assistant responses only in phase two. Review all repair rows separately.

Record provider, model alias and exact revision when available, generation dates, source IDs, statement and proof hashes, alterations and license basis. Verify applicable model-output and upstream redistribution terms before assigning a license. Do not redistribute third-party archives as part of the benchmark by default. No upload has been made.

## Related work to distinguish

- [Learning to Disprove](https://arxiv.org/abs/2603.19514) motivates hypothesis deletion. Compare to its actual evaluation and reward protocol.
- [Formal Conjectures](https://arxiv.org/abs/2605.13171) provides research statements. Keep open problems outside binary supervised labels.
- [Faults in Our Formal Benchmarking](https://arxiv.org/abs/2606.29493) motivates separate checks for statement fidelity and evaluation defects.
- [Lean Workbook](https://arxiv.org/abs/2406.03847) is a reference for paired informal and formal data.

Before claiming novelty, extend the search to premise ablation, contrast sets, counterfactual theorem proving, perturbation benchmarks and proof repair. Record the closest benchmark's units, controls, verification and evaluation splits. If matched deletion is already covered, focus on reproducible bias measurement and external validation.
Batch 4 of Mathlib mutations yielded 92 refutations and three proofs among 95 accepted claims. Report per-verdict scores and compare against constant-verdict baselines. Keep matched controls separate.

## Collection amendment, 21 December 2026

The first 373 retained Mathlib targets include 355 refutations and 18 proofs. Preserve those releases. From b009, sample a separate stratum of premise deletions likely to preserve truth. Aim for half of assignments from this stratum while candidates last. Report supply shortfalls, failed attempts and actual outcomes by stratum. Record the sampling stratum privately and never show a verdict hint in prompts. Consider naturally implied premises alongside unused premises, with separate tags for constructed controls. Require a Lean proof of the exact weakened statement before assigning PROVEN. A proof term that appears to ignore a binder is only a search signal. Reject vacuity and avoid counting trivial duplicated premises as substantive controls. Never remove a valid refutation to meet a quota.

Score only valid certificates. Report proof and refutation success separately, their equal-weight mean and the preregistered whole-family score. Missing or invalid certificates score zero. On novel matched triples, randomize which assumption is removed and hide the sibling tasks from each run. Report independent family counts separately from statement counts.

Keep the registry evaluation families frozen before further training. They are a candidate reserve, not a blind test set yet. Before test selection, independently audit aliases, cross-file dependencies, equivalent statements in synthetic data and shared proof constructions. Exclude contaminated families. Public Mathlib may already occur in base-model pretraining. Commission private independent families for the strongest generalization test.

Historical solutions are a separate research track. Collect five views per result with theorem-level source locations, identify derived exercises, and record proof versus disproof. Independently audit scope and proof dependencies, check redistribution terms, and keep all descendants of each result in one split. Never count proof sketches as Lean certificates. Evaluate their incremental value with a token-matched ablation on unrelated held-out problems.
