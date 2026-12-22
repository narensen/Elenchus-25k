# Historical research audit

Run from the repository root. The user service `elenchus-deepseek.service`
coordinates historical research batches 2 through 80. It runs with the
user's standard OpenCode Go DeepSeek Flash access. The first T3 pilot stays
sealed. Use one coordinator. Do not start manual jobs during automation.

## Unattended operation

The controller is enabled as a systemd user service. Each packet runs in
a separate transient unit and a new standalone OpenCode session. The
controller supplies isolated copies of the assigned data, permits reading
and web fetching only, and publishes the final JSON text after checking
the session, model, reads, completion and input hashes. Before closing a batch the coordinator rechecks the raw logs,
session identities, dispositions and candidate hashes. The model cannot
run shell commands or edit the research ledger. Each unit has a ten-minute
runtime limit. Local job names encode batch, record, stage and attempt.
Inspect dispatch.json and result.json in the stage directory for hashes,
session ID and revision when available. Preserve the local request, input
copies, exit details and raw event logs under
`~/.local/state/elenchus-audit-v1/<unit>/`. Keep these private.

Use the following commands to inspect progress and failures.

    cat research/history_audit/v1/runtime/report.json
    systemctl --user status elenchus-deepseek.service
    journalctl --user -u elenchus-deepseek.service -n 30 --no-pager
    systemctl --user list-units 'elenchus-ds-*.service'

The controller waits two seconds between scans. Assigned includes deferred
packets. See `stages_running` for live units by stage. Start at most one
worker per scan at 4.5 GiB available, two at 5.5 GiB, or four at 7 GiB.
Resume bound packets first. The service fills free slots from the oldest
eligible work. When that leaves room, it takes individual records from
the next group in the frozen plan. All groups share one worker budget.
For fresh packets, prioritize longer remaining
chains within each group using frozen argument and evidence lengths
or the gap and source sizes for recovery. The estimate affects only order.
The initial two-worker trial expands after a successful
answer. It subtracts other active Flash sessions detected in the OpenCode
database from the 20-worker cap. Reserve at least 4.5 GiB available RAM
for new work, hold under memory pressure or below 4 GiB disk, and pause
on model outages. Provider limits trigger persistent backoff and a single
probe after cooldown. Respect longer Retry-After values. No model fallback.
Transport deferrals preserve the same logical assignment. Invalid answers
and local timeouts go through the bounded repair rule. Three consecutive
unusable responses or local timeouts pause new starts for two minutes.

In the live report, `batch` identifies the oldest open group and `batches`
shows provisional counts per group. The top-level `assigned` and `counts`
cover all open groups. Each entry in `active` names its own group.
`history_audit.py check` covers all open manifests. Restarts resume all
outstanding assignments. The controller seals groups strictly in plan
order and rechecks all dispositions against the earlier sealed statements.
An earlier record has priority in a duplicate pair even if it finishes last.

To diagnose closed batches, run `python3 -B scripts/profile_history_audit.py 2 3 4`.
The timing report uses local unit starts and exits for the attempts bound
to each result. For timeouts it uses the result timestamp. Observed time
extends from the first such start through the local seal timestamp.
The two simulations reuse those stage durations and dependencies with
20 slots, two starts per tick and no provider delays or resource holds.
They compare the old review-first order at five seconds with the current
order at two seconds. Treat these as estimates. Compare actual reviewed
notes per hour and quarantine rates over the same wall-clock interval.
After individual refill, group times overlap. Per-group active counts
exclude work on other groups. Never sum overlapping elapsed times.

To pause new dispatches and let current jobs finish, create the marker.
To resume, remove only that marker.

    touch research/history_audit/v1/runtime/PAUSE
    rm -f research/history_audit/v1/runtime/PAUSE

A controller restart picks up live units and completed logs. Stopping the
controller alone lets workers drain for up to ten minutes. To stop the
controller and workers immediately use the following commands.

    systemctl --user disable --now elenchus-deepseek.service
    systemctl --user stop 'elenchus-ds-*.service'

The host must be awake and online. User lingering permits logout. A fresh
installation needs systemd user units, OpenCode on the local account, the
pinned inputs, renderer and test commands below. Install or restore with

    install -m644 scripts/elenchus-deepseek.service ~/.config/systemd/user/elenchus-deepseek.service
    systemctl --user daemon-reload
    systemctl --user enable --now elenchus-deepseek.service

A failed integrity check or a batch with no reviewed notes blocks sealing
and further dispatch. Inspect the journal, resolve the underlying problem and restart the
controller. Never delete immutable outputs to force a restart. The controller
appends batch transitions to HANDOFF.md and exits on completion of the plan.

## Inputs

The original 3,775 IDs are frozen at research/history_recovery/v1/coverage.json.
The seven repairs retain their ledger and mixed provenance. The v1 plan pins
the history and release inputs, keeps Lean modules together, and co-locates
exact repeated statements. Batch one exercises both routes. Later batches
target 50 IDs and never split a component. Open siblings are outside the queue.
The baseline text screen strips the certificate prompt and normalizes Unicode
and whitespace. Prose vs Lean, renamed symbols and equivalent variants still
need mathematical family and elaborated target comparison before any split.
Do not use blind benchmark contents during review.

Install the renderer if absent and reproduce the inventory with

    npm install --prefix "$HOME/.cache/elenchus/history-math" --ignore-scripts --no-fund --no-audit katex@0.16.22
    python3 -B research/history_recovery/v1/reconcile.py
    python3 -B scripts/test_history_audit.py
    python3 -B scripts/test_deepseek_audit.py
    python3 -B scripts/history_audit.py plan
    python3 -B scripts/history_audit.py status

Existing plan bytes must match. Never recreate missing source snapshots.
For manual operation only, if a batch is unopened use `python3 -B scripts/history_audit.py open`.
Keep worker instructions immutable for v1. Preserve old versions on revisions.

## Original T3 pilot protocol

For the pilot and manual reference only. Never use this to resume a local task.

1. For each ready path, use delegate_task with providerInstanceId opencode,
   model opencode-go/deepseek-v4.1-flash, and a deterministic clientRequestId
   built from version, batch, full ID and stage. Tell the worker to follow
   scripts/HISTORY_WORKER.md and the exact packet path. Review2 has the same
   requirements as review. For repair inspect feedback.result and feedback.answer
   before correcting the input. Record the actual task ID immediately with
   the following command, adding --revision when the resolved revision is known.

       python3 -B scripts/history_audit.py bind --id "$id" --stage "$stage" --task "$task" --model opencode-go/deepseek-v4.1-flash

2. On completion confirm provider and task identity, then record the result.
   Never infer completion from a missing file or an answer appearing.
   The ten-minute deadline is reported by status. Cancel an overdue running
   task in T3 before recording a failure. A provider outage should pause new
   dispatches. Avoid burning retries during a shared outage.

       python3 -B scripts/history_audit.py finish --id "$id" --stage "$stage" --task "$task"
       python3 -B scripts/history_audit.py fail --id "$id" --stage "$stage" --task "$task" --reason "$reason"

   Use exactly one command per task. Malformed output, confirmed failure
   or a repair request allows one targeted repair. A reviewer quarantine or
   unsuccessful recovery goes straight to the backlog. Every valid change
   needs a new independent review. Keep all raw inputs and reports. A duplicate
   or unbound artifact blocks processing until its original task is identified.
   Never overwrite files. Tool and provider identity must be checked by the
   coordinator against dispatch receipts. Hash binding cannot authenticate a
   model or prove that a reviewer actually checked a paper.

3. Inspect the candidates, evidence and decisions. Check tests, unresolved
   reasons and source scope before closure. If the coordinator finds a
   defect after a pass, exclude the note before closure using
   `python3 -B scripts/history_audit.py hold --id "$id" --stage "$stage" --reason "$reason"`. Close only the current batch.

       python3 -B scripts/history_audit.py check
       python3 -B scripts/history_audit.py close --batch b001

   The closed research ledger contains one disposition per ID, stage digests
   and task IDs. Full check revalidates even previously closed results. The
   fast status path trusts prior ledgers. Resume at the next unopened batch
   only after checking the closure and recording its checksum in HANDOFF.md.

## Boundary

Reviewed notes and quarantines stay in research. Never copy a CLOSED file
into an SFT release. Rights clearance, cross-source family and split review,
expression leakage checks and independent Lean certification of the exact
claim are separate obligations. A checked historical exercise adds no new
conjecture. No code here exports training data or changes the verified count.
