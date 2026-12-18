#!/usr/bin/env bash
# SCA: Trivy over both built images.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
SCANS="$MODULE_DIR/reports/scans"
CACHE="$MODULE_DIR/.trivy-cache"
mkdir -p "$SCANS" "$CACHE"
cd "$MODULE_DIR"

printf '\n[SCA] Building both images...\n'
docker compose --profile demo build vulnerable fixed

scan_image() {
  local image="$1"; local stem="$2"
  printf '\n[SCA] Trivy scan: %s\n' "$image"
  docker run --rm \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -v "$SCANS:/reports" -v "$CACHE:/root/.cache/" \
    aquasec/trivy:latest image --scanners vuln --format table "$image"
  docker run --rm \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -v "$SCANS:/reports" -v "$CACHE:/root/.cache/" \
    aquasec/trivy:latest image --scanners vuln --format json \
      --output "/reports/trivy-${stem}.json" "$image"
}

scan_image sqli-vulnerable:local vulnerable
scan_image sqli-fixed:local fixed
printf '\n[SCA] JSON reports saved under sqli/reports/scans/.\n'
printf '[SCA] Note: SQL injection is a code flaw, not a vulnerable dependency, so Trivy reports base-image/library CVEs, not the SQLi itself.\n'
