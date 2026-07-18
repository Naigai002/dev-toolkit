#!/usr/bin/env bash
# log_tail.sh - follow a unit log or a file with a short banner
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  log_tail.sh unit <systemd-unit> [lines]
  log_tail.sh file <path> [lines]

Examples:
  log_tail.sh unit nginx.service 50
  log_tail.sh file /var/log/nginx/error.log 100
EOF
}

if [[ $# -lt 2 ]]; then
  usage
  exit 2
fi

mode="$1"
target="$2"
lines="${3:-50}"

case "$mode" in
  unit)
    if ! command -v journalctl >/dev/null 2>&1; then
      echo "journalctl is required for unit mode" >&2
      exit 2
    fi
    echo "== unit: $target (last $lines) =="
    journalctl -u "$target" -n "$lines" --no-pager
    echo
    echo "== following (Ctrl-C to stop) =="
    journalctl -u "$target" -f
    ;;
  file)
    if [[ ! -r "$target" ]]; then
      echo "cannot read: $target" >&2
      exit 1
    fi
    echo "== file: $target (last $lines) =="
    tail -n "$lines" "$target"
    echo
    echo "== following (Ctrl-C to stop) =="
    tail -n 0 -f "$target"
    ;;
  *)
    usage
    exit 2
    ;;
esac
