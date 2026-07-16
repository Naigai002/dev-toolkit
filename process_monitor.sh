#!/usr/bin/env bash
# process_monitor.sh - sample process CPU/mem/threads over time
# Linux only (reads /proc). macOS is not supported.
set -euo pipefail

usage() {
  cat <<EOF
usage: $0 [-n samples] [-i interval_sec] <pid|process_name>
example:
  $0 -n 5 -i 2 nginx
  $0 1234
EOF
}

SAMPLES=5
INTERVAL=1
TARGET=""

while getopts ":n:i:h" opt; do
  case "$opt" in
    n) SAMPLES="$OPTARG" ;;
    i) INTERVAL="$OPTARG" ;;
    h) usage; exit 0 ;;
    *) usage; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

TARGET="${1:-}"
if [[ -z "$TARGET" ]]; then
  usage
  exit 2
fi

if [[ ! -d /proc ]]; then
  echo "error: /proc not found (Linux only)" >&2
  exit 2
fi

resolve_pid() {
  local target="$1"
  if [[ "$target" =~ ^[0-9]+$ ]]; then
    echo "$target"
    return 0
  fi
  # first matching process name
  local pid
  pid=$(pgrep -n -x "$target" 2>/dev/null || true)
  if [[ -z "$pid" ]]; then
    pid=$(pgrep -n -f "$target" 2>/dev/null || true)
  fi
  if [[ -z "$pid" ]]; then
    echo "process not found: $target" >&2
    return 1
  fi
  echo "$pid"
}

read_stats() {
  local pid="$1"
  local stat status rss threads etime
  if [[ ! -r "/proc/$pid/stat" ]]; then
    echo "pid $pid is gone" >&2
    return 1
  fi

  # utime+stime from /proc/<pid>/stat (fields 14 and 15)
  stat=$(cat "/proc/$pid/stat")
  # process name may contain spaces in parentheses; strip carefully
  local rest=${stat#*) }
  local utime stime
  utime=$(echo "$rest" | awk "{print \$12}")
  stime=$(echo "$rest" | awk "{print \$13}")
  local ticks=$((utime + stime))

  status=$(cat "/proc/$pid/status")
  rss=$(echo "$status" | awk "/^VmRSS:/ {print \$2}")
  threads=$(echo "$status" | awk "/^Threads:/ {print \$2}")
  etime=$(ps -p "$pid" -o etime= 2>/dev/null | tr -d " " || echo "?")

  # CPU% approximation between samples using jiffies
  echo "$ticks $rss $threads $etime"
}

PID=$(resolve_pid "$TARGET")
echo "target=$TARGET pid=$PID samples=$SAMPLES interval=${INTERVAL}s"
printf "%-8s %-10s %-10s %-10s %-12s\n" "sample" "cpu_delta" "rss_kb" "threads" "etime"

prev_ticks=""
for ((i=1; i<=SAMPLES; i++)); do
  stats=$(read_stats "$PID") || exit 1
  ticks=$(echo "$stats" | awk "{print \$1}")
  rss=$(echo "$stats" | awk "{print \$2}")
  threads=$(echo "$stats" | awk "{print \$3}")
  etime=$(echo "$stats" | awk "{print \$4}")

  if [[ -z "$prev_ticks" ]]; then
    delta="-"
  else
    delta=$((ticks - prev_ticks))
  fi
  prev_ticks=$ticks

  printf "%-8s %-10s %-10s %-10s %-12s\n" "$i" "$delta" "${rss:-0}" "${threads:-0}" "$etime"
  if (( i < SAMPLES )); then
    sleep "$INTERVAL"
  fi
done
