#!/bin/bash
set -eu
cd "$(dirname "$0")"
py="$HOME/.cache/elenchus/qwen-cuda/bin/python"
"$py" -u experiment.py 42 base proof multi
"$py" -u experiment.py 73 multi proof
"$py" -u experiment.py 109 proof multi
