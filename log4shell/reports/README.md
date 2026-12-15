# Reports and scan evidence

- `cvss-assessment.md` records the published CVSS score/vector and CWE mapping.
- `manual-vs-automated.md` compares the manual analysis, controlled PoC, Semgrep, Trivy, OWASP ZAP and regression coverage using the observed local results.
- `module-report-outline.md` provides the technical contribution for the team report.
- `scans/` contains the JSON/HTML reports and the saved vulnerable-side LDAP callback evidence from the local run.
- `runtime/` is a transient directory used by the PoC and regression scripts. The PoC callback is copied into `scans/` before the regression script clears the runtime file for the fixed-version no-callback check.

The scan reports and callback evidence are included as project artifacts. Gradle build output and the transient runtime file are generated locally.
