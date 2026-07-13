#!/usr/bin/env bash
# healthcheck.sh - quick local service health probe
set -euo pipefail

TARGET="${1:-http://127.0.0.1:8080/health}"
TIMEOUT="${2:-5}"

if ! command -v curl >/dev/null 2>&1; then
  echo "curl is required" >&2
  exit 2
fi

code=$(curl -sS -o /tmp/healthcheck.body -w "%{http_code}" --max-time "$TIMEOUT" "$TARGET" || true)
echo "url=$TARGET"
echo "status=$code"

if [[ "$code" =~ ^2[0-9][0-9]$ ]]; then
  echo "result=ok"
  exit 0
fi

echo "result=fail"
if [[ -s /tmp/healthcheck.body ]]; then
  echo "body:"
  head -c 400 /tmp/healthcheck.body || true
  echo
fi
exit 1
