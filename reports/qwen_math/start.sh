#!/bin/bash
set -eu
cd "$(dirname "$0")"
exec systemd-run --user --collect --unit=qwen-math-pilot --working-directory="$PWD" --property=StandardOutput=append:"$PWD/run.log" --property=StandardError=append:"$PWD/run.log" /bin/bash "$PWD/run.sh"
