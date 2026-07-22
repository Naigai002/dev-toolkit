#!/usr/bin/env bash
# open_ports.sh - list listening TCP/UDP sockets in a short table
set -euo pipefail

if command -v ss >/dev/null 2>&1; then
  echo "== listening sockets (ss) =="
  ss -lntup 2>/dev/null | awk 'NR==1 || /LISTEN|UNCONN/'
  exit 0
fi

if command -v netstat >/dev/null 2>&1; then
  echo "== listening sockets (netstat) =="
  netstat -lntup 2>/dev/null || netstat -anv 2>/dev/null | head -n 80
  exit 0
fi

echo "need ss or netstat" >&2
exit 2
