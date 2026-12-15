# Application Security: Vulnerability Research, PoCs, Fixes and Automated Testing

This repository contains three independent Docker-based application-security labs:

| Module | Vulnerability | CWE |
|---|---|---|
| [`log4shell/`](./log4shell/README.md) | Log4Shell — CVE-2021-44228 | CWE-917 |
| [`sqli/`](./sqli/README.md) | SQL Injection | CWE-89 |
| [`xss/`](./xss/README.md) | Cross-Site Scripting | CWE-79 |

Each module has its own Docker Compose environment, proof of concept, remediation, regression tests, scripts, reports and CI workflow. Modules can be developed and executed independently.

## Run the Log4Shell demo

Requirements: Docker Desktop (or Docker Engine with Compose v2), Bash (Git Bash, WSL, Linux or macOS), `curl`, and an Internet connection for initial image and dependency downloads.

Run the complete demonstration with one command:

```bash
cd log4shell
./scripts/demo.sh
```

The script starts the vulnerable and fixed applications with the local LDAP canary, demonstrates the vulnerable behavior, runs SAST/SCA/DAST scans, verifies the fixed version, executes the regression checks and cleans up the Docker services. It pauses at selected stages so each part can be reviewed before continuing. Individual commands and script descriptions are documented in [`log4shell/README.md`](./log4shell/README.md) and [`log4shell/scripts/README.md`](./log4shell/scripts/README.md).

## CI workflows

- `.github/workflows/log4shell-ci.yml` builds the fixed application, runs the exploit regression tests and cleans up the Docker services.
- `.github/workflows/log4shell-security-scans.yml` runs Semgrep SAST, OWASP ZAP Baseline DAST and Trivy SCA/container scans as a separate workflow.

SQLi and XSS workflows will be added later.
