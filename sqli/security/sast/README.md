# SAST — Semgrep

Custom rule `rules/sqli.yml` detects an SQL query that is built by string
concatenation and passed to `execute()` (the vulnerable pattern, CWE-89).

Run: `./scripts/scan-sast.sh`

Expected: one finding in `app/vulnerable/app.py`, zero findings in
`app/fixed/app.py` (which uses a parameterized query). Reports are written to
`reports/scans/semgrep-vulnerable.json` and `reports/scans/semgrep-fixed.json`.
