# DAST — OWASP ZAP

`./scripts/scan-dast.sh` runs a ZAP **full (active) scan** against the running
vulnerable and fixed apps on the `sqli-lab` Docker network. The active scan
sends test payloads, so it should report an SQL-injection alert on the
vulnerable app and not on the fixed app.

Prerequisite: the stack must be running
(`docker compose --profile demo up -d --build`).

Reports: `reports/scans/zap-vulnerable.{json,html}` and
`reports/scans/zap-fixed.{json,html}`.
