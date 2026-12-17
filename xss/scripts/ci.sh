#!/usr/bin/env bash
set -euo pipefail

trap 'docker compose down --remove-orphans' EXIT
docker compose up -d --build

for attempt in {1..30}; do
  if curl --fail --silent http://127.0.0.1:3000/search >/dev/null; then
    break
  fi
  sleep 1
done

curl --fail --silent http://127.0.0.1:3000/search >/dev/null
python3 tests/regression.py
