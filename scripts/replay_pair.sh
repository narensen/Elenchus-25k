#!/usr/bin/env bash
# Coordinator only. Keep one four-worker replay group active at a time.
set -euo pipefail
shard=${1:?provide shard path}
slot=${shard%/corrected}
slot=${slot##*/s}
[[ $slot =~ ^(0|[1-9][0-9]?)$ ]]
exec 8>/tmp/elen-coordinator-replay
flock 8
export ELEN_REPLAY_WORKERS=4
for script in replay_mathlib prompt_replay; do
  flock "/tmp/elen-lean-$((slot % 4))" python3 "scripts/$script.py" "$shard"
done
