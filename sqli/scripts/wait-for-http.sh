#!/usr/bin/env bash
set -euo pipefail
URL="${1:?Usage: wait-for-http.sh URL [EXPECTED_STATUS] [TIMEOUT_SECONDS]}"
EXPECTED="${2:-200}"
TIMEOUT="${3:-90}"
for ((i=1; i<=TIMEOUT; i++)); do
  STATUS="$(curl --silent --output /dev/null --write-out '%{http_code}' --max-time 2 "$URL" || true)"
  if [[ "$STATUS" == "$EXPECTED" ]]; then
    printf 'Ready: %s (HTTP %s)\n' "$URL" "$STATUS"
    exit 0
  fi
  sleep 1
done
printf 'ERROR: %s did not become ready with HTTP %s within %ss.\n' "$URL" "$EXPECTED" "$TIMEOUT" >&2
exit 1
