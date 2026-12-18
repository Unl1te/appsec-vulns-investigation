#!/usr/bin/env bash
# Runs the pytest exploit suite against the fixed app inside a throwaway
# Python container, so only Docker is required (no local Python needed).
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
docker run --rm --network sqli-lab \
  -e BASE_URL=http://fixed:5000 \
  -v "$MODULE_DIR/tests:/tests:ro" \
  python:3.12-slim \
  sh -c "pip install --quiet pytest requests && pytest -v /tests"
