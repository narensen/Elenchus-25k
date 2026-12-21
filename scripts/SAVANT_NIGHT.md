# Savant overnight collection

Run from the repository root. The user systemd service uses the local OpenCode account with automatic tool approval for unattended drafting. It is not a security sandbox. Use only trusted assignments. Keep the host awake and online.

- Read the rolling morning summary with `cat research/savant_bulk02/night/report.json`. Counts cover sealed bulk02 drafts, including holds. See night/savant_bulk01.txt for earlier totals. Check the updated time and provenance errors.
- Pause new starts with `touch research/savant_bulk02/night/PAUSE`. Resume with `rm research/savant_bulk02/night/PAUSE`.
- Stop local workers with `systemctl --user disable --now elenchus-savant`. This does not stop existing T3 assignments. Resume with `systemctl --user enable --now elenchus-savant`.
- Inspect with `journalctl --user -u elenchus-savant`. To reinstall after editing, copy scripts/elenchus-savant.service to ~/.config/systemd/user/ and run `systemctl --user daemon-reload`.
- One retry per interrupted local shard, including restarts. Inspect held shards and source notes before repair. External assignments are never reclaimed automatically. The scheduler checks capacity every minute, starts up to two at a time and caps combined open assignments at 30. It cannot detect unregistered writers. Verify provider and attempt logs before any later rewrite. No draft is automatically approved.

## Historical queue
The user service elenchus-history waits for all 100 bulk02 assignments before filling spare slots, counting both prior ledgers. Read research/history_night/report.json, jobs.json and per-module logs. An open Mathlib assignment continues to reserve a slot. The two services share the bulk02 PAUSE file. Use research/history_night/PAUSE to pause only history. Stop with systemctl --user disable --now elenchus-history. The queue runs until exhausted or stopped, including after morning. Never restage over existing outputs. No source tags imply certification. DONE marks processing only, and held or unresolved entries require separate handling. Source rights and independent audit remain pending.

### History capacity

The coordinator refills up to two slots every 20 seconds. The base limit of 30 includes other open assignments. History alone may test 32 and then 35 under the conditions below. A pause file, a provider cooldown, an unavailable model, memory pressure, less than 5.5 GiB available for a new start or a slow five-minute window stops new starts. An active queue without any completed messages in that window also holds new starts. Existing jobs keep their one-hour deadline across coordinator restarts.

The original Mathlib signal is the p95 time of assistant messages started and completed in five minutes. It remains in `capacity.p95_completed_seconds`. The history scheduler also includes messages **finished** in that window even if they started earlier. For historical Savant jobs only, it scales durations for large generations using the observed 85 tokens/second baseline from Dec 22, 01:18–02:18 IST.

```
generated = output + reasoning
baseline_seconds = max(42, generated / 85)
equivalent_seconds = elapsed_seconds * 42 / baseline_seconds
```

When the p95 of equivalent seconds exceeds 84, the history service holds refills. This preserves the 84-second limit up to 3,570 generated tokens and detects sustained generation below 42.5 tokens/second on longer responses. Missing token data falls back to the actual elapsed time. Input and cache tokens never earn a timing allowance.

The service checks complete log lines during live jobs. Provider errors, retries or plain CLI diagnostics can trigger a cooldown. Text and tool output do not trigger it. A throttle or timeout backs off for at least five minutes and honors longer Retry-After values. New starts resume at a lower ceiling for a five-minute window, 20 or 10 after repeated failures. Read `research/history_night/report.json` for the latest reason, starts, active list and both timings. Review `research/history_night/throughput.jsonl` for the local sequence of samples. Compare differences in proof and disproof draft counts over equal elapsed periods. Count unresolved cases separately. Those counts are provisional, with no verification credit.

### Reference files

The prompt supplies JOBS.md, assigned rows, candidate paper links and any prepared references. The worker still reads the pinned source, independently establishes relevance and checks evidence. Reference metadata and links alone never establish a solution.

The coordinator looks ahead at up to six eligible groups on refill, without reserving them. A single background downloader fetches only SHA-pinned GitHub Lean source files from raw.githubusercontent.com, with no redirects and at most one request per second. The local `.sources` cache uses SHA-256. The worker receives its own read-only copy, original URL and digest under its job in `jobs.json`. Cache misses leave the original links available.

For a long webfetch result, the coordinator checks the local OpenCode session, job, tool call, message, URL and output path before copying the text into `rNNNN/references/JOB/tool_ID.txt` with a provenance sidecar. Only plain UTF-8 text up to 4 MiB without NUL bytes is accepted. External directory access remains denied. All references stay outside the training and evaluation exports.

Run `python3 -B -Werror scripts/test_night.py` from the repository root for offline checks.


### History refill and recovery trials

History starts one worker with at least 5.5 GiB available and two with at least 6.5 GiB, subject to the remaining shared slots. Mathlib keeps its original allocation and 30-slot cap. The history ceiling starts at 30. Each increase to 32 and then 35 needs five consecutive minutes within two slots of the current limit, at least 6.5 GiB available and adjusted p95 at most 63 seconds. Falling below the trial conditions resets the timer. Below 5.5 GiB, memory pressure, a pause, missing completions, cooldown or adjusted p95 above 84 seconds resets the trial ceiling to 30. Existing work drains normally. Provider backoff takes precedence. Compare distinct draft IDs per hour and unresolved counts before treating higher concurrency as an improvement.

After 15 minutes without log progress, check CPU time on the same OpenCode stdio server over at least 60 seconds. If it spends at least 80% of one core and the log remains unchanged, terminate that job as a local spin. The one-hour deadline still applies independently. Use Linux PID file descriptors and check launcher arguments, log inode, service cgroup and server parentage. Preserve all partials and logs. The regular queue collects completed IDs and permits just one retry for missing IDs. Search the service journal for 'local CPU spin' or 'timeout'. Never start a competing writer.
