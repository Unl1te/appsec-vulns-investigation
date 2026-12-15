# SCA — Trivy

`../../scripts/scan-sca.sh` builds the vulnerable and fixed images, scans both through the local Docker Engine socket using Trivy, prints a table and stores JSON results in `reports/scans/`.

The vulnerable image contains Log4j Core 2.14.1. The fixed image uses Log4j 2.25.6, which removes the Log4Shell dependency finding for CVE-2021-44228. The scan can still report unrelated vulnerabilities in the legacy Spring Boot dependency tree or base image; an updated Log4j dependency does not imply that every component is vulnerability-free.

The Trivy image is pulled using the `latest` tag at execution time, so the generated reports may reflect a newer scanner and vulnerability database than an earlier run.
