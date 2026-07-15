#!/usr/bin/env bash
# ssl_check.sh - show TLS cert expiry for a host
set -euo pipefail

HOST="${1:-}"
PORT="${2:-443}"

if [[ -z "$HOST" ]]; then
  echo "usage: $0 <host> [port]" >&2
  exit 2
fi

if ! command -v openssl >/dev/null 2>&1; then
  echo "openssl is required" >&2
  exit 2
fi

# Fetch leaf cert end date
end_date=$(
  echo | openssl s_client -servername "$HOST" -connect "${HOST}:${PORT}" 2>/dev/null     | openssl x509 -noout -enddate 2>/dev/null     | cut -d= -f2
)

if [[ -z "${end_date:-}" ]]; then
  echo "failed to read certificate for ${HOST}:${PORT}" >&2
  exit 1
fi

# Convert to epoch on macOS/Linux
if date -j >/dev/null 2>&1; then
  end_epoch=$(date -j -f "%b %d %T %Y %Z" "$end_date" "+%s")
else
  end_epoch=$(date -d "$end_date" "+%s")
fi
now_epoch=$(date "+%s")
days_left=$(( (end_epoch - now_epoch) / 86400 ))

echo "host=$HOST"
echo "port=$PORT"
echo "expires=$end_date"
echo "days_left=$days_left"

# Color thresholds: green >30, yellow <=30, red <=7
if [[ $days_left -le 7 ]]; then
  printf "status=\033[31mCRITICAL\033[0m\n"
  exit 2
elif [[ $days_left -le 30 ]]; then
  printf "status=\033[33mWARNING\033[0m\n"
  exit 1
else
  printf "status=\033[32mOK\033[0m\n"
  exit 0
fi
