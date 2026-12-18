# Scripts (SQLi module)

All scripts are run from the `sqli/` directory and require Docker (Compose v2),
Bash and `curl`.

| Script | Purpose |
|---|---|
| `demo.sh` | Full guided demonstration (stack → PoC → SAST → SCA → DAST → regression → cleanup). |
| `ci.sh` | CI entry point: build/start the fixed app, run regression tests, fail if an exploit succeeds. |
| `run-vulnerable-poc.sh` | Start the vulnerable app and run the two SQL injection attacks. |
| `regression.sh` | Run the pytest exploit suite against the fixed app (in a throwaway container). |
| `scan-sast.sh` | Semgrep scan of the vulnerable and fixed source. |
| `scan-sca.sh` | Trivy scan of both images. |
| `scan-dast.sh` | OWASP ZAP full scan of the running vulnerable and fixed apps. |
| `wait-for-http.sh` | Helper: wait until a URL returns an expected HTTP status. |
| `stop.sh` | Stop and remove the lab services. |
