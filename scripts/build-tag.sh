#!/usr/bin/env bash
# Prints the local image tag: the 12-char commit hash, plus -dirty when the tree has changes.
set -euo pipefail

tag="$(git rev-parse --short=12 HEAD)"
if [ -n "$(git status --porcelain)" ]; then
  tag="${tag}-dirty"
fi
printf '%s\n' "$tag"
