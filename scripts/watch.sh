#!/usr/bin/env bash
# Re-runs a single problem's test every time its solution.sql is saved.
# Uses entr if installed; otherwise falls back to a stat-based poll loop
# (entr requires `sudo apt install entr`, which this harness cannot run
# non-interactively — see LEARNING.md).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target="${1:?usage: watch.sh <problem-number-or-folder-prefix>}"

dir="$(find "$ROOT_DIR/problems" -maxdepth 1 -type d -name "${target}*" | sort | head -n1)"
if [[ -z "$dir" ]]; then
  echo "No problem folder matching '$target' under $ROOT_DIR/problems"
  exit 1
fi
sol="$dir/solution.sql"

if command -v entr >/dev/null 2>&1; then
  echo "Watching $sol (entr) ..."
  echo "$sol" | entr -c "$ROOT_DIR/scripts/run.sh" "$target"
else
  echo "entr not found - using poll-based fallback (~0.3s latency)."
  echo "For instant reruns: sudo apt install entr"
  echo "Watching $sol ..."
  last=""
  while true; do
    cur="$(stat -c %Y "$sol" 2>/dev/null || echo 0)"
    if [[ "$cur" != "$last" ]]; then
      clear
      "$ROOT_DIR/scripts/run.sh" "$target" || true
      last="$cur"
    fi
    sleep 0.3
  done
fi
