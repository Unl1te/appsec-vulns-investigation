# Manual analysis versus automated scanner findings

## Observed results

The results below are based on the local Docker lab run on 15 December 2026. The original JSON and HTML reports are stored in `reports/scans/`.

| Method / tool | What it checks | Vulnerable version | Fixed version | Interpretation |
|---|---|---|---|---|
| Manual source review | Flow of the `X-Api-Version` request header into the Log4j message. | `MainController.java` concatenates the untrusted header into `logger.info(...)` at line 18. | The fixed controller validates the value and uses parameterized logging. | Manual review identifies the unsafe data flow and explains why it is dangerous. |
| Controlled PoC | A JNDI lookup in the request header and whether the local LDAP canary receives a request. | The saved evidence contains an LDAP `search` and a subsequent LDAP protocol operation from the vulnerable app. The canary records that it returned no LDAP entry or remote class. | The regression run generated no LDAP callback from the fixed app. | The vulnerable-side callback is confirmed. This demonstrates JNDI/LDAP lookup only, not remote command execution. |
| Semgrep SAST 1.188.0 | The custom rule for untrusted request data concatenated into a Log4j message. | One `ERROR` finding: `log4shell.security.sast.rules.java.untrusted-header-concatenated-into-log4j-message`, at `MainController.java:18`; mapped to CWE-917. No scan errors. | Zero findings. No scan errors. | The configured source rule detects the vulnerable logging pattern and no longer matches the fixed controller. This is a targeted custom rule, not a complete Java security audit. |
| Trivy SCA / image scan | Known vulnerabilities in OS packages, Java dependencies and detected binaries in both images. | 315 findings: 15 Critical, 55 High, 218 Medium, 21 Low and 6 Unknown. It detects **CVE-2021-44228 (Critical)** in `log4j-core:2.14.1`, together with other Log4j-related findings. | 306 findings: 13 Critical, 54 High, 212 Medium, 21 Low and 6 Unknown. No Log4j package finding and no CVE-2021-44228 finding in the report. | Java-package findings decrease from 124 to 115. Nine Log4j-related Java findings disappear after the dependency update. The fixed image is not vulnerability-free: 184 OS-package findings, 7 Go-binary findings and 115 Java-package findings remain. |
| OWASP ZAP Baseline DAST 2.17.1 | Passive crawling and inspection of HTTP responses and headers. | Three alerts: missing/invalid Cross-Origin-Resource-Policy (Low), missing X-Content-Type-Options (Low), and storable/cacheable content (Informational). | The same three alerts remain. The fixed scan summary reports 65 PASS, 3 WARN-NEW and 0 FAIL. | ZAP did not report Log4Shell. The baseline does not send the JNDI payload through `X-Api-Version`, so its results are not a Log4Shell-specific test. The repeated alerts are separate HTTP-hardening observations. |
| Regression test / local CI | Valid request, malicious test header and absence of an LDAP callback on the fixed app. | The vulnerable-side JNDI callback is covered by the dedicated PoC. | All three regression checks passed: valid header returned HTTP 200, JNDI-style header returned HTTP 400, and no LDAP callback was recorded. The local CI entry point also passed. | The fixed app was rebuilt, the fixed service and canary started, the regression checks passed, and Compose removed the vulnerable app, fixed app, LDAP canary and `log4shell-lab` network. |

## Trivy detail

The vulnerable image contains `org.apache.logging.log4j:log4j-core` version `2.14.1`. Trivy reports CVE-2021-44228 as Critical, as well as other Log4j advisories affecting the old dependency. The fixed image resolves Log4j to `2.25.6`; the Trivy report contains no Log4j package findings and no CVE-2021-44228 entry.

The overall count falls from 315 to 306, but this is not a clean image. The report still contains findings outside the Log4j dependency, including 184 OS-package findings and 7 findings for a detected Go binary in both images. The Java findings fall from 124 to 115. The main security conclusion is that the target Log4j vulnerability is no longer detected, not that every dependency or base-image issue has been eliminated.

## ZAP detail

Both JSON reports contain the same three alerts. The two Low alerts concern the `Cross-Origin-Resource-Policy` and `X-Content-Type-Options` response headers. The Informational alert concerns content that can be stored or cached. These issues are not the Log4Shell root cause and were not changed by the Log4j remediation.

The fixed scan completed with 65 PASS, 3 WARN-NEW and 0 FAIL-NEW. Each ZAP JSON also records one `insight.log.error` item. No separate `zap.log` is included in the scan artifacts, so no further cause is assigned to that insight.

## Regression and CI result

The local regression test passed all three checks: a valid API version returned HTTP 200, the JNDI-style header returned HTTP 400, and no LDAP callback was recorded for the fixed service. The same checks passed again when `scripts/ci.sh` rebuilt and started the fixed application and LDAP canary. The local CI entry point printed `[CI] All checks passed`. Compose removed `log4shell-vulnerable-1`, `log4shell-fixed-1`, `log4shell-ldap-canary-1` and the `log4shell-lab` network.

## Overall comparison

Manual review and the controlled PoC identify the vulnerable request-to-Log4j path. Semgrep independently flags the unsafe source pattern and no longer flags the fixed controller. Trivy independently confirms that the vulnerable dependency contains CVE-2021-44228 and that the fixed image no longer contains that finding, while also showing unrelated residual image vulnerabilities. ZAP contributes passive HTTP-hardening observations but does not test the JNDI lookup path. The PoC and regression test are therefore the relevant checks for the specific Log4Shell behavior.
