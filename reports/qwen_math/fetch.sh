#!/bin/bash
set -eu
mkdir -p ~/.cache/elenchus/qwen-math
cd ~/.cache/elenchus/qwen-math
for f in config.json generation_config.json tokenizer_config.json tokenizer.json merges.txt vocab.json model.safetensors; do
curl -fsSL --retry 4 -C - "https://huggingface.co/Qwen/Qwen2.5-Math-1.5B-Instruct/resolve/aafeb0fc6f22cbf0eaeed126eff8be45b0360a35/$f" -o "$f"
done
