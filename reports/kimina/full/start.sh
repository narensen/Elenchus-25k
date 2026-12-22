#!/bin/bash
set -eu
cd "$(dirname "$0")"
exec systemd-run --user --collect --unit=kimina-full --working-directory="$PWD" --property=StandardOutput=append:"$PWD/run.log" --property=StandardError=append:"$PWD/run.log" "$HOME/.cache/elenchus/qwen-cuda/bin/python" -u train.py base multi grpo proof
