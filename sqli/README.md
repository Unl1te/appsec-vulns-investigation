# SQL Injection (SQLi)

## Task
A small Flask + PostgreSQL application is deployed in Docker to demonstrate SQL
Injection in a controlled local environment, analyze the root cause in the
source code, implement a secure fix, and verify the fix with automated
regression tests, SAST, DAST and SCA.

## Vulnerability Information
- **Application / repository:** custom minimal Flask + PostgreSQL app (in `app/`).
- **Application version / commit:** this repository.
- **Vulnerability name:** SQL Injection
- **CWE:** CWE-89 (Improper Neutralization of Special Elements used in an SQL Command)
- **CVE (if applicable):** not applicable (generic weakness, not a specific CVE).
- **CVSS version, score and vector:** 3.1 — 7.5 (High) — `CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:N/A:N` (see `reports/cvss-assessment.md`).
- **Affected component / code location:** `app/vulnerable/app.py`, the `index()` route (query built by string concatenation).
- **Root cause:** user input is concatenated directly into the SQL query string, so the database cannot separate data from command.
- **Attack surface / scenario:** the `name` query parameter of the user-search page.
- **Impact:** disclosure of all user records and passwords without authentication.

## Implementation
- **Docker setup:** `docker-compose.yml` defines `db` (PostgreSQL), `vulnerable` (:8081, `demo` profile) and `fixed` (:8082).
- **PoC:** `./scripts/run-vulnerable-poc.sh` (payloads `' OR '1'='1` and `' UNION SELECT username, password FROM users -- `).
- **Secure fix:** parameterized query in `app/fixed/app.py` — `cur.execute("... WHERE username = %s", (name,))`.
- **Defense in depth:** input validation, least-privilege database user, password hashing (not plaintext), disabling debug mode.
- **Regression tests:** `tests/test_sqli.py` (run by `./scripts/regression.sh`).
- **CI command or workflow:** `./scripts/ci.sh`, wired in `.github/workflows/sqli-ci.yml`.

## Security Scanning
- **SAST tool and findings:** Semgrep, custom rule `security/sast/rules/sqli.yml` — flags the vulnerable line; clean on the fixed source. (`./scripts/scan-sast.sh`)
- **DAST tool and findings:** OWASP ZAP full scan — see `reports/scans/zap-*.html`. (`./scripts/scan-dast.sh`)
- **Dependency / container scan:** Trivy over both images — base-image/library CVEs only; SQLi is not a dependency issue. (`./scripts/scan-sca.sh`)
- **Manual vs. automated findings:** see `reports/manual-vs-automated.md`.

## How to run
```bash
cd sqli
./scripts/demo.sh        # full guided demo
# or individually:
docker compose --profile demo up -d --build
./scripts/run-vulnerable-poc.sh
./scripts/scan-sast.sh
./scripts/scan-sca.sh
./scripts/scan-dast.sh
./scripts/ci.sh
./scripts/stop.sh
```

## Evidence
- **Screenshots / evidence:** see `reports/scans/` (scan outputs) and the screenshots folder in the report.
- **Docker Hub image:** https://hub.docker.com/r/eclipsseii/sqli-fixed
