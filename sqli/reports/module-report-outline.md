# SQLi Module — Report Outline

1. Vulnerability overview — SQL Injection, CWE-89, CVSS 7.5 (High).
2. Attack surface and scenario — the `name` parameter of the user-search endpoint.
3. Environment preparation — Flask + PostgreSQL, Docker Compose, vulnerable/ and fixed/.
4. Exploitation (PoC) — boolean (`' OR '1'='1`) and UNION password-leak attacks.
5. Root-cause analysis (code level) — string concatenation into `execute()`.
6. Secure fix and defense-in-depth — parameterized query; least-privilege DB user,
   input validation, password hashing, disable debug.
7. Regression tests in CI — pytest exploits run against the fixed app; CI fails if an exploit succeeds.
8. SAST / DAST / SCA vs manual — see `manual-vs-automated.md`.
9. Difficulties and new skills.
10. Conclusion.

See the full write-up for details; evidence screenshots are listed in the module `README.md`.
