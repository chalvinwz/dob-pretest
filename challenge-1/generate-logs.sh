#!/usr/bin/env bash
# Generate dummy nginx access logs with kscarlett/nginx-log-generator,
# split into one file per minute: logs/HHMM00-access.log (like the brief).
#
# Usage: ./generate-logs.sh [MINUTES] [RATE]
#   MINUTES  how long to run the generator (default: 4)
#   RATE     log lines per second (default: 10)
set -euo pipefail

MINUTES="${1:-4}"
RATE="${2:-10}"
OUT_DIR="$(dirname "$0")/logs"
TZ_NAME="${TZ:-Asia/Jakarta}"
NAME="nginx-log-generator"

mkdir -p "$OUT_DIR"
docker rm -f "$NAME" >/dev/null 2>&1 || true

echo "Generating logs for $MINUTES minute(s) at $RATE lines/s (TZ=$TZ_NAME)..."
# The image has no arm64 build, so force amd64 (emulated on Apple Silicon).
# Mount zoneinfo so the log timestamps use our timezone instead of UTC.
docker run -d --name "$NAME" --platform linux/amd64 \
  -e RATE="$RATE" -e TZ="$TZ_NAME" \
  -v /usr/share/zoneinfo:/usr/share/zoneinfo:ro \
  kscarlett/nginx-log-generator >/dev/null

sleep $((MINUTES * 60))

# Split by minute: [18/Dec/2026:17:18:42 -> logs/171800-access.log
docker logs "$NAME" 2>/dev/null | awk -v dir="$OUT_DIR" '
  {
    split(substr($4, 2), t, /[\/:]/)
    print > (dir "/" t[4] t[5] "00-access.log")
  }
'
docker rm -f "$NAME" >/dev/null

echo "Done:"
wc -l "$OUT_DIR"/*.log
