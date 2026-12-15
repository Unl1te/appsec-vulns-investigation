# Log4Shell lab architecture

```mermaid
flowchart LR
    User[Local curl / browser] -->|127.0.0.1:8081| Vuln[Spring Boot vulnerable\nLog4j 2.14.1]
    User -->|127.0.0.1:8082| Fixed[Spring Boot fixed\nLog4j 2.25.6 + validation]
    Vuln -->|JNDI LDAP lookup| Canary[LDAP canary\nprivate Compose network]
    Fixed -. no callback expected .-> Canary
    Canary --> Evidence[reports/runtime/ldap-callbacks.jsonl]
    SAST[Semgrep] --> Results[reports/scans/]
    SCA[Trivy] --> Results
    DAST[OWASP ZAP Baseline] --> Results
    CI[GitHub Actions] --> Tests[Regression test]
    Tests --> Fixed
```

Only the two HTTP ports are published, and both are bound to loopback. The LDAP canary is not published to the host. The vulnerable app is enabled by the Compose `demo` profile; the fixed app and canary are available for the default CI path.
