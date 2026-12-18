#!/usr/bin/env bash
# Count HTTP 500 errors in the last 10 minutes of every *.log file in a directory.
#
# Usage: ./count-500.sh [DIR] [NOW]
#   DIR  directory with the log files (default: .)
#   NOW  reference time "YYYY-MM-DD HH:MM:SS" (default: current time)
#
# Assumes the logs and this machine use the same timezone.
set -euo pipefail

DIR="${1:-.}"
NOW="${2:-}"
WINDOW_MINUTES=10

# GNU date (Linux) and BSD date (macOS) take different flags.
if date --version >/dev/null 2>&1; then
  to_epoch()  { date -d "$1" +%s; }
  fmt_epoch() { date -d "@$1" +"$2"; }
else
  to_epoch()  { date -j -f "%Y-%m-%d %H:%M:%S" "$1" +%s; }
  fmt_epoch() { date -r "$1" +"$2"; }
fi

if [ -n "$NOW" ]; then
  now_epoch=$(to_epoch "$NOW")
else
  now_epoch=$(date +%s)
fi
start_epoch=$((now_epoch - WINDOW_MINUTES * 60))

# Sortable timestamps, e.g. 20230216213600
now_ts=$(fmt_epoch "$now_epoch" "%Y%m%d%H%M%S")
start_ts=$(fmt_epoch "$start_epoch" "%Y%m%d%H%M%S")

shopt -s nullglob
files=("$DIR"/*.log)
if [ ${#files[@]} -eq 0 ]; then
  echo "No .log files found in $DIR" >&2
  exit 1
fi

echo "Executed at $(fmt_epoch "$now_epoch" "%Y-%m-%dT%H:%M:%S").000"
echo

for f in "${files[@]}"; do
  # $4 = "[16/Feb/2023:21:28:12", $9 = status code
  count=$(awk -v start="$start_ts" -v now="$now_ts" '
    BEGIN {
      split("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec", m, " ")
      for (i = 1; i <= 12; i++) mon[m[i]] = sprintf("%02d", i)
    }
    $9 == 500 {
      # [16/Feb/2023:21:28:12 -> 20230216212812
      split(substr($4, 2), t, /[\/:]/)
      ts = t[3] mon[t[2]] t[1] t[4] t[5] t[6]
      if (ts > start && ts <= now) n++
    }
    END { print n + 0 }
  ' "$f")
  printf "There were %8d HTTP 500 errors in ./%s in the last %d minutes.\n" \
    "$count" "$(basename "$f")" "$WINDOW_MINUTES"
done
