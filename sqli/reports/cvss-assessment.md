# CVSS Assessment — SQL Injection (CWE-89)

- **CVSS version:** 3.1
- **Base score:** 7.5 (High)
- **Vector:** `CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:N/A:N`

| Metric | Value | Reason |
|---|---|---|
| Attack Vector (AV) | Network (N) | The search endpoint is reachable over HTTP. |
| Attack Complexity (AC) | Low (L) | A single crafted request triggers the exploit. |
| Privileges Required (PR) | None (N) | No account is needed. |
| User Interaction (UI) | None (N) | No victim action is required. |
| Scope (S) | Unchanged (U) | Impact stays within the application's own database. |
| Confidentiality (C) | High (H) | All user records and passwords can be read. |
| Integrity (I) | None (N) | The demonstrated PoC only reads data (the endpoint runs SELECT). |
| Availability (A) | None (N) | No denial of service is demonstrated. |

Note: if the same flaw were reached through a query that also modifies data,
Integrity would be High and the score would rise to 9.1 (Critical). The 7.5
score reflects the confidentiality impact actually demonstrated.
