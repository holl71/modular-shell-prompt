#!/usr/bin/env bash
set -euo pipefail

target="${1:-$HOME/.bashrc}"
repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
marker="# shell-prompt"

if grep -qF "$marker" "$target" 2>/dev/null; then
  printf 'Prompt hook already present in %s\n' "$target"
  exit 0
fi

printf '\n%s\nsource "%s/prompt.sh"\n' "$marker" "$repo_dir" >> "$target"
printf 'Added prompt hook to %s\n' "$target"
