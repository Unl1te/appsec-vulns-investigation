#!/usr/bin/env bash
# SAST: Semgrep over the vulnerable and the fixed source with a custom SQLi rule.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd -- "$MODULE_DIR/.." && pwd)"
mkdir -p "$MODULE_DIR/reports/scans"

printf '\n[SAST] Scanning the VULNERABLE source (one finding is expected)...\n'
docker run --rm -v "$REPO_ROOT:/src" semgrep/semgrep:latest \
  semgrep scan --no-error --config /src/sqli/security/sast/rules/sqli.yml \
  --json --output /src/sqli/reports/scans/semgrep-vulnerable.json \
  /src/sqli/app/vulnerable

printf '\n[SAST] Scanning the FIXED source (the SQLi pattern should NOT be found)...\n'
docker run --rm -v "$REPO_ROOT:/src" semgrep/semgrep:latest \
  semgrep scan --no-error --config /src/sqli/security/sast/rules/sqli.yml \
  --json --output /src/sqli/reports/scans/semgrep-fixed.json \
  /src/sqli/app/fixed

printf '\n[SAST] Reports saved under sqli/reports/scans/ (semgrep-vulnerable.json, semgrep-fixed.json).\n'
