#!/usr/bin/env bash
# One-command demonstration of the whole SQLi module.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$MODULE_DIR"

pause() { printf '\n--- %s --- (press Enter to continue)\n' "$1"; read -r _; }

pause "Start the vulnerable + fixed stack"
docker compose --profile demo up --detach --build
"$SCRIPT_DIR/wait-for-http.sh" http://127.0.0.1:8081/health 200 90
"$SCRIPT_DIR/wait-for-http.sh" http://127.0.0.1:8082/health 200 90

pause "Exploit the vulnerable app (PoC)"
"$SCRIPT_DIR/run-vulnerable-poc.sh"

pause "SAST (Semgrep)"
"$SCRIPT_DIR/scan-sast.sh"

pause "SCA (Trivy)"
"$SCRIPT_DIR/scan-sca.sh"

pause "DAST (OWASP ZAP)"
"$SCRIPT_DIR/scan-dast.sh"

pause "Regression tests against the fixed app"
"$SCRIPT_DIR/regression.sh"

pause "Stop and clean up"
"$SCRIPT_DIR/stop.sh"
printf '\n[demo] Done. Scan reports are in sqli/reports/scans/.\n'
