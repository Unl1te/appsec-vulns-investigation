# DAST — OWASP ZAP Baseline

`../../scripts/scan-dast.sh` runs the official ZAP stable Docker image on the `log4shell-lab` network and saves one JSON and one HTML report for each application version under `reports/scans/`.

This is a **baseline** scan. It spiders the target and waits for passive scanning; it does not perform active attacks. It also does not inject a Log4Shell string into the custom `X-Api-Version` request header. A clean result is therefore not evidence that CVE-2021-44228 is absent. The LDAP callback PoC and regression test exercise that specific request path.

Reference: https://www.zaproxy.org/docs/docker/baseline-scan/
