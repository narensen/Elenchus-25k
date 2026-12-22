#!/bin/bash
set -eu
cd "$(dirname "$0")"
exec systemd-run --user --collect --unit=kimina-long42 --working-directory="$PWD" --property=StandardOutput=append:"$PWD/long42.log" --property=StandardError=append:"$PWD/long42.log" "$HOME/.cache/elenchus/qwen-cuda/bin/python" -u long42.py 42
