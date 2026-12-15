# Log4Shell scripts

All scripts are Bash scripts. Run them from the `log4shell/` directory unless an example shows otherwise. The Docker Compose commands use the project configuration in this directory.

## Main workflow scripts

### `demo.sh`

Runs the complete local demonstration:

1. Builds and starts the vulnerable app, fixed app and LDAP canary.
2. Waits until both HTTP applications are ready.
3. Prints the lab configuration, CVSS assessment, vulnerable dependency and vulnerable controller source.
4. Runs the controlled vulnerable-version PoC.
5. Runs Semgrep, Trivy and OWASP ZAP.
6. Shows the fixed controller and dependency version.
7. Runs the fixed-version regression test and the local CI entry point.
8. Stops the Docker services and removes the demo network.

Run:

```bash
./scripts/demo.sh
```

The script pauses at selected stages and continues when Enter is pressed. The PoC payload and scan commands are executed automatically.

### `ci.sh`

Builds and starts the fixed application and LDAP canary, waits for the fixed application to return HTTP 200, runs `regression.sh`, and stops the Compose services when the script exits. Its cleanup includes the `demo` profile, so a vulnerable container left by a previous demo run is also removed.

Run:

```bash
./scripts/ci.sh
```

This is the entry point used by `.github/workflows/log4shell-ci.yml`.

### `stop.sh`

Provides manual cleanup. It is not called by the other scripts; `demo.sh` and `ci.sh` perform their own cleanup. It stops and removes the Log4Shell Compose services, including the vulnerable service in the `demo` profile, and removes the Compose network when it is no longer in use.

Run:

```bash
./scripts/stop.sh
```

### `run-vulnerable-poc.sh`

Sends the controlled JNDI/LDAP test header to the vulnerable application at `http://127.0.0.1:8081/`. `demo.sh` invokes this script at the PoC stage. It can also be run manually and requires the demo Compose stack to be running. The script clears the temporary runtime event file, sends the request, waits for the LDAP canary callback, prints the recorded event and copies the evidence to `reports/scans/ldap-callback-evidence.jsonl`.

The canary records the LDAP lookup and returns no directory object, remote class or command. The PoC demonstrates the JNDI callback only.

Run after starting the demo stack:

```bash
docker compose --profile demo up -d --build
./scripts/run-vulnerable-poc.sh
```

### `wait-for-http.sh`

Waits until an HTTP endpoint returns the expected status code or the timeout expires. It sends a normal readiness request with `X-Api-Version: 1.0.0` and prints the ready endpoint when the expected response is received.

Usage:

```bash
./scripts/wait-for-http.sh URL [EXPECTED_STATUS] [TIMEOUT_SECONDS]
```

Defaults are HTTP `200` and `90` seconds. The helper is used by `demo.sh`, `ci.sh` and the security-scan workflow to ensure the applications are ready before tests or scans begin.

## Test and scan scripts

| Script | Purpose |
|---|---|
| `regression.sh` | Checks that a valid API version returns HTTP 200, the JNDI-style header is rejected with HTTP 400, and the fixed app produces no LDAP callback. The fixed app and LDAP canary must already be running. |
| `scan-sast.sh` | Runs the custom Semgrep rule against vulnerable and fixed Java source and saves JSON reports in `reports/scans/`. |
| `scan-sca.sh` | Builds both application images, scans them with Trivy and saves JSON reports in `reports/scans/`. |
| `scan-dast.sh` | Runs OWASP ZAP Baseline against both services on the Compose network and saves JSON and HTML reports in `reports/scans/`. The demo stack must be running. |

The three scan scripts can be run separately after the demo stack is started. `scan-sast.sh` and `scan-sca.sh` can also be run independently; `scan-dast.sh` requires both applications to be reachable on the Compose network.
