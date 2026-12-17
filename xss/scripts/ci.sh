#!/usr/bin/env bash
set -euo pipefail

trap 'docker compose down --remove-orphans' EXIT
docker compose up -d --build
python3 tests/regression.py
