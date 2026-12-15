#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd -- "$MODULE_DIR/.." && pwd)"
SCANS="$MODULE_DIR/reports/scans"
mkdir -p "$SCANS"

printf '\n[SAST] Scanning the intentionally vulnerable source (one finding is expected)...\n'
docker run --rm -v "$REPO_ROOT:/src" semgrep/semgrep:latest \
  semgrep scan --no-error --config /src/log4shell/security/sast/rules/log4shell.yml \
  --json --output /src/log4shell/reports/scans/semgrep-vulnerable.json \
  /src/log4shell/app/vulnerable/src/main/java

printf '\n[SAST] Scanning the fixed source (the Log4Shell pattern should not be found)...\n'
docker run --rm -v "$REPO_ROOT:/src" semgrep/semgrep:latest \
  semgrep scan --no-error --config /src/log4shell/security/sast/rules/log4shell.yml \
  --json --output /src/log4shell/reports/scans/semgrep-fixed.json \
  /src/log4shell/app/fixed/src/main/java

printf '\n[SAST] Reports saved under log4shell/reports/scans/.\n'
printf '[SAST] Both JSON reports contain the findings for their respective source versions.\n'
