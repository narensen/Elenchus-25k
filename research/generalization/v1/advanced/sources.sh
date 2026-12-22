#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p work
checkout() {
  if [ ! -e "work/$1" ]; then
    git clone --filter=blob:none --no-checkout "https://github.com/openstax/$2.git" "work/$1"
    git -C "work/$1" sparse-checkout set modules collections
    git -C "work/$1" checkout --detach "$3"
  fi
  test "$(git -C "work/$1" rev-parse HEAD)" = "$3"
  git -C "work/$1" diff --quiet HEAD -- modules collections LICENSE README.md
}
checkout calc osbooks-calculus-bundle a1d4e43b56e53f7022f9eb04f727ee3b7d2c3ea3
checkout stats osbooks-introductory-statistics-bundle 50ec91749080bb040b57bb40c34337cacc994cba
