#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
SCANS="$MODULE_DIR/reports/scans"
CACHE="$MODULE_DIR/.trivy-cache"
mkdir -p "$SCANS" "$CACHE"

printf '\n[SCA] Building both images...\n'
cd "$MODULE_DIR"
docker compose --profile demo build vulnerable fixed

scan_image() {
  local image="$1"
  local stem="$2"
  printf '\n[SCA] Trivy scan: %s\n' "$image"
  docker run --rm \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -v "$SCANS:/reports" \
    -v "$CACHE:/root/.cache/" \
    aquasec/trivy:latest image --scanners vuln --format table "$image"
  docker run --rm \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -v "$SCANS:/reports" \
    -v "$CACHE:/root/.cache/" \
    aquasec/trivy:latest image --scanners vuln --format json \
      --output "/reports/trivy-${stem}.json" "$image"
}

scan_image log4shell-vulnerable:local vulnerable
scan_image log4shell-fixed:local fixed
printf '\n[SCA] JSON reports saved under log4shell/reports/scans/.\n'
printf '[SCA] The fixed Log4j dependency removes CVE-2021-44228; unrelated dependency and base-image findings may remain.\n'
