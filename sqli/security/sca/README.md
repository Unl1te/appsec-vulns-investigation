# SCA — Trivy

`./scripts/scan-sca.sh` scans both built images (`sqli-vulnerable:local`,
`sqli-fixed:local`) with Trivy.

Note: SQL injection is a flaw in the application code, not in a third-party
dependency, so Trivy does not detect the SQLi itself. It reports known CVEs in
the base image and installed packages. SCA is included for completeness and to
keep tooling comparable across modules.

Reports: `reports/scans/trivy-vulnerable.json` and
`reports/scans/trivy-fixed.json`.
