#!/usr/bin/env bash
# disk_report.sh - quick disk usage snapshot for ops checks
set -euo pipefail

TARGET="${1:-/}"
TOP_N="${2:-10}"

echo "== df -h =="
df -h "$TARGET" || df -h

echo
echo "== largest items under $TARGET (top $TOP_N) =="
if command -v du >/dev/null 2>&1; then
  # macOS and Linux compatible-ish; may need sudo for some dirs
  du -h -d 1 "$TARGET" 2>/dev/null | sort -hr | head -n "$TOP_N" || true
else
  echo "du not found"
fi

echo
echo "== inode usage =="
df -i "$TARGET" 2>/dev/null || true
