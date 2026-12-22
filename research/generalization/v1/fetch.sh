#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p work/gsm
for f in LICENSE grade_school_math/data/{train,test}.jsonl; do
  dest="work/gsm/${f##*/}"
  if [[ ! -e "$dest" ]]; then
    curl -fsSL "https://raw.githubusercontent.com/openai/grade-school-math/3101c7d5072418e28b9008a6636bde82a006892c/$f" -o "$dest.tmp"
    mv "$dest.tmp" "$dest"
  fi
done
if [[ ! -e work/book ]]; then
  git clone --filter=blob:none --no-checkout https://github.com/openstax/osbooks-college-algebra-bundle.git work/book
  git -C work/book sparse-checkout set modules collections
  git -C work/book checkout --detach 4922e46ebc04326979e19392ccc2384cb8b9076c
fi
test "$(git -C work/book rev-parse HEAD)" = 4922e46ebc04326979e19392ccc2384cb8b9076c
git -C work/book diff --quiet HEAD -- modules collections LICENSE README.md
sha256sum -c inventory/source.sha256
