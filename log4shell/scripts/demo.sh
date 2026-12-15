#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$MODULE_DIR"

pause() {
  printf '\n%s\n' "$1"
  read -r -p 'Press ENTER to continue... ' _
}

printf '============================================================\n'
printf 'Log4Shell investigation: vulnerable version vs fixed version\n'
printf 'CVE-2021-44228 | Local Docker-only demonstration\n'
printf '============================================================\n'
printf '\n[0/7] Starting the isolated lab...\n'
docker compose --profile demo up --detach --build
"$SCRIPT_DIR/wait-for-http.sh" http://127.0.0.1:8081/ 200 90
"$SCRIPT_DIR/wait-for-http.sh" http://127.0.0.1:8082/ 200 90

printf '\n[1/7] Lab architecture and vulnerability classification.\n'
sed -n '1,130p' docker-compose.yml
cat reports/cvss-assessment.md
printf '\nVulnerable Log4j dependency pin:\n'
grep -n -E 'log4j|2\.14\.1' app/vulnerable/build.gradle
printf '\nVulnerable controller source:\n'
sed -n '1,120p' app/vulnerable/src/main/java/fr/christophetd/log4shell/vulnerableapp/MainController.java
pause '[2/7] Send the controlled JNDI payload to the vulnerable app. The local LDAP canary should record a callback.'
"$SCRIPT_DIR/run-vulnerable-poc.sh"
pause '[3/7] Security scans: SAST, SCA and DAST. Reports are saved under reports/scans/.'
"$SCRIPT_DIR/scan-sast.sh"
"$SCRIPT_DIR/scan-sca.sh"
"$SCRIPT_DIR/scan-dast.sh"
pause '[4/7] Fixed code: maintained Log4j LTS, allowlist validation, and parameterized logging.'
sed -n '1,140p' app/fixed/src/main/java/fr/christophetd/log4shell/vulnerableapp/MainController.java
printf '\nFixed Log4j dependency pin:\n'
grep -n -E '2\.25\.6|log4j' app/fixed/build.gradle
pause '[5/7] Replay the same payload against the fixed app. It should return HTTP 400 and create no LDAP callback.'
"$SCRIPT_DIR/regression.sh"
pause '[6/7] Run the exact CI entry point locally: build fixed app, start Docker, run regression tests, stop Docker.'
"$SCRIPT_DIR/ci.sh"
printf '\n[7/7] Demo complete. Evidence files are in reports/scans/ and reports/runtime/.\n'
