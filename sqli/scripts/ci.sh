#!/usr/bin/env bash
# CI entry point: build and start ONLY the fixed app (+ db), run the exploit
# regression tests, and fail if any exploit succeeds.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$MODULE_DIR"

cleanup() {
  local status=$?
  trap - EXIT
  if [[ "$status" -ne 0 ]]; then
    docker compose logs --no-color || true
  fi
  docker compose --profile demo down --remove-orphans || true
  exit "$status"
}
trap cleanup EXIT

printf '\n[CI] Building and starting the fixed application and the database...\n'
docker compose up --detach --build fixed
"$SCRIPT_DIR/wait-for-http.sh" http://127.0.0.1:8082/health 200 90
printf '\n[CI] Running exploit regression tests against the fixed app...\n'
"$SCRIPT_DIR/regression.sh"
printf '\n[CI] All checks passed. Docker services will now be stopped.\n'
