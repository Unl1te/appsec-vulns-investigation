#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
SCANS="$MODULE_DIR/reports/scans"
mkdir -p "$SCANS"
cd "$MODULE_DIR"

if ! docker network inspect log4shell-lab >/dev/null 2>&1; then
  echo 'ERROR: Docker network log4shell-lab is missing. Start the demo stack first:' >&2
  echo '  docker compose --profile demo up -d --build' >&2
  exit 1
fi

scan_one() {
  local target="$1"
  local label="$2"
  printf '\n[DAST] OWASP ZAP baseline scan: %s\n' "$target"
  docker run --rm --user 0:0 --network log4shell-lab \
    -v "$SCANS:/zap/wrk/:rw" \
    ghcr.io/zaproxy/zaproxy:stable \
    zap-baseline.py -t "$target" -m 1 -I \
      -J "zap-${label}.json" -r "zap-${label}.html"
}

scan_one http://vulnerable:8080/ vulnerable
scan_one http://fixed:8080/ fixed
printf '\n[DAST] HTML and JSON reports saved under log4shell/reports/scans/.\n'
printf '[DAST] ZAP Baseline is a passive scan; it does not send Log4Shell payloads. Treat a clean result as a coverage limitation, not proof that the CVE is absent.\n'
