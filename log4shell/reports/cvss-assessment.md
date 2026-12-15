# CVSS assessment — CVE-2021-44228

**Published CVSS:** 10.0 Critical, CVSS 3.1. This is the NVD assessment for CVE-2021-44228, not a new score calculated for the local demonstration container.

**Vector:** `CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:C/C:H/I:H/A:H`

| Metric | Value | Rationale |
|---|---|---|
| Attack Vector (AV) | Network | The vulnerable value can be supplied through an HTTP request to an exposed application. |
| Attack Complexity (AC) | Low | The attacker does not need a special race or unusual preconditions in the vulnerable configuration. |
| Privileges Required (PR) | None | The affected request path in the sample has no authentication requirement. |
| User Interaction (UI) | None | No victim action is needed after the vulnerable service is reachable. |
| Scope (S) | Changed | Successful exploitation can affect resources beyond the vulnerable logging component. |
| Confidentiality (C) | High | Successful code execution may expose application data and secrets available to the process. |
| Integrity (I) | High | Successful code execution may modify application data or resources available to the process. |
| Availability (A) | High | Successful code execution may disrupt or stop the application and its resources. |

**CWE mapping:** NVD lists CWE-20, CWE-400, CWE-502 and CWE-917 for this CVE. This module uses **CWE-917** as the primary classification because the root cause demonstrated here is attacker-controlled expression/JNDI lookup processing in a log message. The other NVD mappings are retained above rather than silently discarded.

**Important distinction:** the local canary PoC only proves the JNDI/LDAP lookup callback. It does not demonstrate the full arbitrary-code-execution impact used in the published CVSS assessment. The score describes the CVE under its affected conditions, not the intentionally limited proof in this repository.

Source: [NVD CVE-2021-44228](https://nvd.nist.gov/vuln/detail/CVE-2021-44228).
