#!/bin/bash
set -eu
p="$HOME/.cache/elenchus/qwen-cuda/bin/python"
"$p" -u evaluate.py kimina 16
while pgrep -f "^curl .*Qwen/Qwen2.5-Math-1.5B-Instruct/resolve/.*model.safetensors" >/dev/null;do sleep 10;done
if ! echo "08faf1e950173bb44c11d26df28c55da7237dc55c77dbc1cbae4a5d7584540d9  $HOME/.cache/elenchus/qwen-math/model.safetensors"|sha256sum -c -;then bash fetch.sh;fi
"$p" -u train.py
for arm in qwen qwen_sft kimina kimina_grpo; do
 "$p" -u evaluate.py "$arm"
 "$p" -u score.py "$arm"
done
