# Manual vs. Automated Findings — SQL Injection

| Method | Detected SQLi? | Notes |
|---|---|---|
| Manual exploitation | Yes | `' OR '1'='1` returns all users; `' UNION SELECT username, password FROM users -- ` leaks every password, including the admin password. |
| SAST — Semgrep | Yes | Custom rule `sqli-string-concat-in-execute` flags the concatenated query in `app/vulnerable/app.py`. No finding in `app/fixed/app.py`. |
| DAST — OWASP ZAP (full scan) | Yes | ZAP active scan raised an "SQL Injection" alert on the vulnerable app; the fixed (parameterized) app did not. |
| SCA — Trivy | No (not applicable) | SQLi is a code flaw, not a vulnerable dependency; Trivy reports base-image/library CVEs only. |

## Summary
Manual testing and SAST agreed on the exact vulnerable line. DAST confirms the
flaw from the outside on the running application. SCA does not apply to this
class of bug. This shows that no single tool finds everything and that manual
analysis plus multiple tool types give the most complete picture.
