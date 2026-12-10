#!/usr/bin/env bash
# Checks the justfile contract: recipe list, positional arguments, build-tag.sh output.
# Run by "just test".
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
fail() { echo "check-justfile: $*" >&2; exit 1; }

[ -f "$root/justfile" ] || fail "justfile missing"
summary="$(just --justfile "$root/justfile" --summary)"
[ "$summary" = "build default test" ] || fail "unexpected recipes: '$summary'"
grep -q '^set positional-arguments' "$root/justfile" || fail "justfile lacks 'set positional-arguments'"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git clone -q "$root" "$tmp/clone"
cd "$tmp/clone"
tag="$(bash "$root/scripts/build-tag.sh")"
[[ "$tag" =~ ^[0-9a-f]{12}$ ]] || fail "clean tree: expected 12 hex chars, got '$tag'"
echo change >> README.md
tag="$(bash "$root/scripts/build-tag.sh")"
[[ "$tag" =~ ^[0-9a-f]{12}-dirty$ ]] || fail "dirty tree: expected 12 hex chars plus -dirty, got '$tag'"
echo "check-justfile: ok"
