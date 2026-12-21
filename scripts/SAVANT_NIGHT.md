# Savant overnight collection

Run from the repository root. The user systemd service uses the local OpenCode account with automatic tool approval for unattended drafting. It is not a security sandbox. Use only trusted assignments. Keep the host awake and online.

- Read the rolling morning summary with `cat research/savant_bulk02/night/report.json`. Counts cover sealed bulk02 drafts, including holds. See night/savant_bulk01.txt for earlier totals. Check the updated time and provenance errors.
- Pause new starts with `touch research/savant_bulk02/night/PAUSE`. Resume with `rm research/savant_bulk02/night/PAUSE`.
- Stop local workers with `systemctl --user disable --now elenchus-savant`. This does not stop existing T3 assignments. Resume with `systemctl --user enable --now elenchus-savant`.
- Inspect with `journalctl --user -u elenchus-savant`. To reinstall after editing, copy scripts/elenchus-savant.service to ~/.config/systemd/user/ and run `systemctl --user daemon-reload`.
- One retry per interrupted local shard, including restarts. Inspect held shards and source notes before repair. External assignments are never reclaimed automatically. The scheduler checks capacity every minute, starts up to two at a time and caps combined open assignments at 30. It cannot detect unregistered writers. Verify provider and attempt logs before any later rewrite. No draft is automatically approved.

## Historical queue
The user service elenchus-history waits for all 100 bulk02 assignments before filling spare slots, counting both prior ledgers. Read research/history_night/report.json, jobs.json and per-module logs. An open Mathlib assignment continues to reserve a slot. The two services share the bulk02 PAUSE file. Use research/history_night/PAUSE to pause only history. Stop with systemctl --user disable --now elenchus-history. The queue runs until exhausted or stopped, including after morning. Never restage over existing outputs. No source tags imply certification. DONE marks processing only, and held or unresolved entries require separate handling. Source rights and independent audit remain pending.
