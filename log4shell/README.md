# Log4Shell — CVE-2021-44228

This module reproduces the vulnerable request-logging path from [`christophetd/log4shell-vulnerable-app`](https://github.com/christophetd/log4shell-vulnerable-app), demonstrates a controlled JNDI/LDAP callback inside an isolated Docker network, applies a dependency and code-level fix, and verifies the fix with an automated regression test.

> **Safety and scope.** The proof of concept is intentionally limited to a request that causes the vulnerable Log4j version to contact a local LDAP canary. The canary records the LDAP search and returns no directory object, class, or command. The demo does not perform remote code execution. Both HTTP applications bind to `127.0.0.1`; LDAP is exposed only inside the private Compose network. Do not publish this lab or run the vulnerable service on a public interface.

## Vulnerability information

| Field | Assessment |
|---|---|
| Vulnerability | Log4Shell / Apache Log4j2 JNDI lookup injection |
| CVE | [CVE-2021-44228](https://nvd.nist.gov/vuln/detail/CVE-2021-44228) |
| Primary CWE | [CWE-917 — Improper Neutralization of Special Elements used in an Expression Language Statement](https://cwe.mitre.org/data/definitions/917.html) |
| Additional CWE mappings listed by NVD | CWE-20, CWE-400, CWE-502 and CWE-917. CWE-917 is used here as the primary mapping for the expression/JNDI lookup root cause. |
| CVSS | **10.0 Critical (CVSS 3.1)** |
| CVSS vector | `CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:C/C:H/I:H/A:H` |
| Vulnerable dependency | `org.apache.logging.log4j:log4j-core:2.14.1` |
| Fixed dependency | `org.apache.logging.log4j:log4j-core:2.25.6` (Apache Log4j 2.25.x LTS line) |
| Application source | Spring Boot sample app by Christophe TD; original project is linked above and its license is preserved in `app/UPSTREAM-LICENSE`. |

NVD describes affected Log4j2 versions as 2.0-beta9 through 2.15.0, with the noted backported security releases excluded. NVD assigns the 10.0 CVSS 3.1 score and lists the CWE mappings above. The score is the published CVE score, not a separately calculated score for this deliberately constrained local lab.

## What is vulnerable in the code?

The controller is derived from the upstream source and is located in `app/vulnerable/src/main/java/fr/christophetd/log4shell/vulnerableapp/MainController.java`. The header has a default value (`1.0.0`) so a passive web scanner can reach the route without needing a custom header; a supplied header still overrides it. The original repository uses JDK 8u181; this lab uses Java 17 in both images and explicitly disables LDAP remote-codebase loading. That keeps the PoC focused on the JNDI callback while preserving the vulnerable Log4j 2.14.1 message-lookup behavior. It is not a byte-for-byte reproduction of the upstream runtime or its full RCE conditions.



```java
@GetMapping("/")
public String index(@RequestHeader(value = "X-Api-Version", defaultValue = "1.0.0") String apiVersion) {
    logger.info("Received a request for API version " + apiVersion);
    return "Hello, world!";
}
```

The request header is attacker-controlled. The controller concatenates it directly into a message and sends that message to Log4j 2.14.1. In affected Log4j versions, `${jndi:...}` lookup expressions in log messages can cause JNDI resolution. In this lab, the resulting LDAP request is observed by the local canary.

**Attack surface:** unauthenticated `GET /`, specifically the `X-Api-Version` request header.

**Root cause:** untrusted input is placed into a Log4j message without a safe logging boundary, while the application uses an affected Log4j Core version with message lookup substitution behavior.

**Potential impact in affected real deployments:** depending on the Java runtime and deployment conditions, successful exploitation can lead to remote code execution with the privileges of the application process, exposing confidentiality, integrity and availability. The supplied lab PoC deliberately stops at recording the JNDI/LDAP callback.

## Repository layout

See [`docs/architecture.md`](./docs/architecture.md) for a Mermaid diagram.

```text
log4shell/
├── app/
│   ├── vulnerable/          # Upstream sample, pinned to Log4j 2.14.1
│   └── fixed/               # Log4j 2.25.6 LTS + validation + parameterized logging
├── tools/ldap-canary/       # Local LDAP listener; records lookups, returns no object
├── docker-compose.yml
├── tests/                   # Regression test documentation
├── security/
│   ├── sast/                # Custom Semgrep rule
│   ├── dast/                # OWASP ZAP baseline-scan notes
│   └── sca/                 # Trivy image-scan notes
├── scripts/                 # Demo, CI, PoC, readiness, test and scan scripts
├── reports/                 # Scan reports, callback evidence and assessments
└── docs/                    # Architecture
```

## Run the full demo

### Requirements

- Docker Desktop or Docker Engine with Docker Compose v2.
- Bash: Git Bash on Windows, WSL, Linux or macOS.
- `curl` available in the Bash environment.
- Internet access for the first Docker image and Gradle dependency downloads.

### Run the complete demo with one command

From the repository root:

```bash
cd log4shell
./scripts/demo.sh
```

The script starts both app versions and the LDAP canary, demonstrates the vulnerable callback, runs the three scanners, checks the fixed version, then executes the same CI entry point used by GitHub Actions. It pauses at selected stages and continues when Enter is pressed. The final CI stage removes the app containers, the canary and the demo network. Individual stage commands are listed below, and all script purposes are documented in [`scripts/README.md`](./scripts/README.md).

### Run the stages separately

Start the two applications and the canary:

```bash
docker compose --profile demo up -d --build
```

The vulnerable app is reachable only from the local machine at `http://127.0.0.1:8081/`; the fixed app is at `http://127.0.0.1:8082/`. The LDAP listener is not published to the host.

Run the vulnerable PoC:

```bash
./scripts/run-vulnerable-poc.sh
```

Expected evidence: `reports/runtime/ldap-callbacks.jsonl` receives a JSON line with `"operation": "search"`, and `docker compose logs ldap-canary` prints `JNDI_CALLBACK`. The request may still return an HTTP response; the proof is the LDAP callback, not the response body.

Run the scanners:

```bash
./scripts/scan-sast.sh
./scripts/scan-sca.sh
./scripts/scan-dast.sh
```

Run the fixed-version regression test:

```bash
./scripts/regression.sh
```

Expected results:

- A normal API version such as `1.2.3` returns HTTP 200.
- The same JNDI-style header returns HTTP 400.
- No LDAP callback is recorded for the fixed service.

Run the CI entry point locally:

```bash
./scripts/ci.sh
```

It builds and starts the fixed application plus the canary, waits for the application, runs the regression checks, and stops the containers in an exit trap. It intentionally does not start the vulnerable profile.

Stop a demo stack manually:

```bash
./scripts/stop.sh
```

## Secure fix

The fixed version applies multiple layers:

1. **Upgrade Log4j:** all `org.apache.logging.log4j` modules are aligned to Apache Log4j `2.25.6`, the current 2.25.x LTS release as of 14 December 2026. This is the primary remediation for CVE-2021-44228.
2. **Validate the header:** only 1–32 characters from `[A-Za-z0-9._-]` are accepted. Invalid values receive HTTP 400 before being logged.
3. **Use parameterized logging:** `logger.info("Received a request for API version {}", apiVersion)` avoids constructing a message by concatenating request data.
4. **Reduce runtime privileges:** both app containers run as a non-root UID, with a read-only root filesystem, a restricted `/tmp`, dropped Linux capabilities and `no-new-privileges`.
5. **Keep the vulnerable service isolated:** the demo ports bind to loopback; the LDAP canary is only addressable on the Compose network.

The version upgrade is the essential fix. Input validation, safe logging, least privilege and network isolation are defense-in-depth measures; they do not replace dependency patching.

## Security scanning and observed results

| Tool | Type | Observed vulnerable result | Observed fixed result |
|---|---|---|---|
| Semgrep 1.188.0 | SAST | One custom-rule `ERROR` finding at `MainController.java:18`, mapped to CWE-917. | No findings; no scan errors. |
| Trivy | SCA / container | 315 findings in total; includes CVE-2021-44228 (Critical) in `log4j-core:2.14.1`. | 306 findings in total; no Log4j package findings and no CVE-2021-44228 entry. Other OS and dependency findings remain. |
| OWASP ZAP Baseline 2.17.1 | DAST | Two Low alerts (Cross-Origin-Resource-Policy, X-Content-Type-Options) and one Informational cacheability alert. | The same three alerts remain. The fixed scan reports 65 PASS, 3 WARN-NEW and 0 FAIL. No Log4Shell-specific finding was produced. |

Trivy's total count decreases from 315 to 306, and Java-package findings decrease from 124 to 115. The fixed image still has 306 findings, so the result must not be described as a vulnerability-free image. Both ZAP JSON reports also contain one `insight.log.error` insight. The scan artifacts do not include a separate `zap.log`, so no further cause is assigned to that insight.

## Regression and local CI results

The local regression test passed all three checks: a valid API version returned HTTP 200, the JNDI-style header returned HTTP 400, and no LDAP callback was recorded for the fixed service. The same checks passed again when `scripts/ci.sh` rebuilt and started the fixed application and LDAP canary. The local CI entry point printed `[CI] All checks passed`. The final cleanup removed `log4shell-vulnerable-1`, `log4shell-fixed-1`, `log4shell-ldap-canary-1` and the `log4shell-lab` network.

Semgrep and Trivy directly support the source-pattern and dependency-remediation findings. ZAP Baseline is passive and does not send the JNDI payload in the custom `X-Api-Version` header. Its results describe additional HTTP-hardening observations, not a Log4Shell test. See [`reports/manual-vs-automated.md`](./reports/manual-vs-automated.md) for the full comparison and links to the generated evidence in `reports/scans/`.

## CI workflows

- `.github/workflows/log4shell-ci.yml` runs `log4shell/scripts/ci.sh` on relevant pushes and pull requests. It is the required regression gate.
- `.github/workflows/log4shell-security-scans.yml` runs Semgrep, Trivy and ZAP separately, then uploads reports as a workflow artifact.

Both workflows are independent of SQLi and XSS module readiness.

### Docker Hub image

- https://hub.docker.com/r/unl1te/log4shell-fixed

## Scan and PoC evidence

The `reports/scans/` directory contains the Semgrep, Trivy and OWASP ZAP outputs for both application versions, together with the saved vulnerable-side LDAP callback event. The CVSS assessment and manual-versus-automated comparison are documented in `reports/`.

## References

- [Original vulnerable application](https://github.com/christophetd/log4shell-vulnerable-app)
- [NVD: CVE-2021-44228](https://nvd.nist.gov/vuln/detail/CVE-2021-44228)
- [MITRE CWE-917](https://cwe.mitre.org/data/definitions/917.html)
- [Apache Log4j download and maintenance status](https://logging.apache.org/log4j/2.x/download.html)
- [Apache Log4j release notes](https://logging.apache.org/log4j/2.x/release-notes.html)
- [OWASP ZAP Baseline Scan documentation](https://www.zaproxy.org/docs/docker/baseline-scan/)
- [Semgrep](https://semgrep.dev/)
- [Trivy](https://trivy.dev/)
