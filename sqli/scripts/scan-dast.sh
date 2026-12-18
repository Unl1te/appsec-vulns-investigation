#!/usr/bin/env bash
# DAST: OWASP ZAP full (active) scan against the vulnerable and fixed apps.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
SCANS="$MODULE_DIR/reports/scans"
mkdir -p "$SCANS"
cd "$MODULE_DIR"

if ! docker network inspect sqli-lab >/dev/null 2>&1; then
  echo 'ERROR: Docker network sqli-lab is missing. Start the demo stack first:' >&2
  echo '  docker compose --profile demo up -d --build' >&2
  exit 1
fi

scan_one() {
  local target="$1"; local label="$2"
  printf '\n[DAST] OWASP ZAP full scan: %s\n' "$target"
  docker run --rm --user 0:0 --network sqli-lab \
    -v "$SCANS:/zap/wrk/:rw" \
    ghcr.io/zaproxy/zaproxy:stable \
    zap-full-scan.py -t "$target" -I \
      -J "zap-${label}.json" -r "zap-${label}.html"
}

scan_one http://vulnerable:5000/ vulnerable
scan_one http://fixed:5000/ fixed
printf '\n[DAST] HTML and JSON reports saved under sqli/reports/scans/.\n'
printf '[DAST] The full (active) scan sends test payloads; it should flag SQL injection on the vulnerable app and not on the fixed app.\n'
