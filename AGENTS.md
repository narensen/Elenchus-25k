# Elenchus agent handoff

Read this file and [the live checkpoint](HANDOFF.md) before starting. The coordinator maintains both. Update the checkpoint whenever work starts, a branch changes state, a batch closes, or control transfers. Update these instructions when the workflow changes. Keep progress messages short and report distinct conjectures separately from training rows.

## Resume

1. Check `git status -sb`, the working directory, and the checkpoint's artifact paths and hashes. Preserve existing work, including untracked files. A fresh checkout may lack the local dataset. Never regenerate or overwrite a missing snapshot to make a check pass.
2. Resume unfinished verification first. Reconcile completed worker outputs with the saved assignments. Avoid repeating jobs or counting the same result twice. Record active task IDs, provider, output paths and next action so another session can resume.
3. The goal is 20,000 distinct verified training conjectures. Count each retained target once across all views and batches. Keep training, GRPO, development controls, research sketches and held-out evaluation separate. See [the study plan](paper/PLAN.md).

## Batch rule

**Verify every generated branch before advancing to the next batch.** A branch means a worker shard or generation stream, including work delivered on a Git branch. Verify the actual content that will be integrated. A worker's success message, a compile count or an old approval alone cannot clear it.

- Before generation, create a new batch directory with a manifest of assigned IDs, source and family, split, provenance, toolchain, worker and expected paths. Assign each family to one split before mutation. Preserve sibling claims, aliases, repairs and translations in that split.
- Use isolated writer directories. The coordinator owns integration and checkpoint updates. Parallelize within the current batch and start verification as each shard arrives. Workers never approve their own work. For delegated generation and review use standard OpenCode DeepSeek Flash (`opencode`, `opencode-go/deepseek-v4.1-flash`). Never use Fast. Record the resolved revision when available. If unavailable, report it and continue local checks without silently switching models.
- Record each branch as generated, verifying, then verified or quarantined. A mixed branch can close only after separating failed records and verifying the retained subset. Save a disposition for every assigned ID, including missing, invalid, timed-out and duplicate records. No unresolved or quarantined material enters training.
- After all branches close, verify the combined export against the retained subset, including cross-branch duplicates and leakage. Reconcile assigned IDs with accepted and excluded IDs, check row alignment and counts, and write checksums and a scorecard. Only then mark the batch closed, update HANDOFF.md and continue to the next authorized batch without waiting for routine confirmation.

## Verification gates

1. Validate schema, ID coverage, exact target and imports, binders, verdict and source provenance. Reject altered or ill-typed targets. Check duplicates by normalized text, Lean expression comparison and mathematical family review. Track related claims even if the syntax differs.
2. Independently compile the exact exported certificate in a fresh process under the pinned environment. Check `#print axioms` against only `propext`, `Classical.choice`, `Quot.sound`. Reject placeholders, custom axioms, unsafe escapes and native_decide. Run untrusted submissions in isolation. Existing local scripts assume trusted development input.
3. PROVEN requires a proof of the target. BROKEN requires a formal refutation. For premise deletions require the same witness to satisfy retained assumptions, falsify the conclusion and violate the removed premise. For matched benchmark families also verify seed satisfiability and both deletion directions. Solver failure never establishes falsity.
4. Have a separate reviewer check the exact exported explanations, hypotheses, witnesses, LaTeX, prompts, extensions and alternative arguments against the target. Bind review to content hashes. Reverify changed content and obtain fresh independent review of substantive corrections. Preserve raw reports and record corrections separately.
5. Keep the ten views tagged. Core views are verdict and proof, method, hypothesis analysis and intuition. Include textbook solution, informal-to-Lean translation, conjecture formulation and extension. Include repair only with a reproducible actual error and byte-identical fixed proof. Include an alternative only for a distinct valid method. Drop flawed optional views and recheck the remaining cluster. Never pad counts.
6. Validate the final JSONL and manifest together, all math formatting, proof bytes, verdict counts and split registry. Preserve immutable inputs and versioned outputs. A formatting pass cannot establish mathematical correctness.

## Avoid stalled batches

- Default to one targeted repair and recheck after a failed attempt. Bound solver and worker jobs by time or compute budget recorded at dispatch. If the retry fails or a job cannot finish, isolate the affected IDs with diagnostics, artifact hash, attempts and next recovery action. Move them to the repair backlog and continue unaffected work. Never repeatedly retry the same failing input.
- If a shared verifier, environment or split check fails, diagnose it once across the affected branch. Keep unverified data quarantined. Continue independent work. If nothing can be verified, record the batch as blocked with the exact dependency and recovery command. Do not mark it successful or start another dependent generation batch.
- For asynchronous T3 delegates follow the tool's completion instructions. Avoid polling, spinning or launching duplicates. A pending worker is not a failed worker. Account for late outputs separately and never silently reopen a frozen release.
- On handoff record even partial progress. Include the last verified artifact, open branches and task IDs, commands run, exclusions, pending decisions and the next executable step. Keep the original research scope and the user's latest instructions authoritative.

## Streaming Mathlib batches
Use exactly two simultaneous workers per active shard. Run scripts/stream_queue.py BATCH from the root with submit and finish for the solver, next and review for the reviewer. Next blocks on filesystem events until an unreviewed record appears or DRAINED is returned after DONE and complete coverage. Resume from durable files. Keep corrections separate for coordinator recheck. DRAINED alone does not authorize release.
Before release check that each exported prompt elaborates independently and matches the installed mutation. Include explicit types and universe declarations when required. Keep compiler states and genuine failed attempts as separate optional artifacts.

Starting with b004, run 10 parallel shards per batch (20 agents total, 10 solvers and 10 independent reviewers). Use five pairs (10 agents) if capacity is limited. Keep each family in one shard. Give each pair a separate shard directory containing manifest.jsonl, solver/ and review/ and use that directory as BATCH in stream_queue.py. Plan 10 candidates per pair initially. Record assignments and task IDs before handoff. Limit concurrent Lean processes to available memory and CPU. Measure elapsed time and verified claims per hour. Reconcile all shards against the combined batch manifest and check cross-shard leakage before advancing.

## Token budget
Aim for 4,000 Inkling content tokens per distinct accepted training claim averaged over all its views and the full corpus. Before each batch closure run uv run scripts/token_budget.py reports/tokens/BATCH phase3/b003 ... with every additional accepted export directory listed once in order through the current batch. The script already includes release4_checked, b001 and b002. Check totals against the release ledger. Report per-claim prompt and assistant counts, batch and cumulative means, and remaining required mean in HANDOFF.md. Use that remaining mean to plan future batches. Review shortfalls for useful verified enrichment such as intermediate lemmas, actual repair traces or distinct strategies. Never pad, duplicate, or reject a complete solution for length. Do not count raw logs, held-out examples or chat formatting.
If a reviewer returns early, reconcile with python3 scripts/review_coverage.py SHARD on solver completion. Resume missing reviews only through a fresh review assignment after the prior reviewer ends.

For future parallel dispatches, stagger the two roles per shard. Start its independent reviewer when a submission is available at a completion event. If none is available before solver completion, start review then. Overlap review with other shards where possible. A completion reporting a blocking wait may receive a provider continuation. Treat it as pending until the reviewer is confirmed finished. Missing files alone do not establish reviewer inactivity. Keep the durable queue and all verification gates.
