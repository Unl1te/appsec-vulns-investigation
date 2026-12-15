# Regression tests

`../scripts/regression.sh` is the integration regression test. It assumes `fixed` and `ldap-canary` are running from `docker-compose.yml`.

The test checks three conditions:

1. A normal version header still returns HTTP 200.
2. A Log4Shell-style JNDI header is rejected with HTTP 400.
3. The LDAP canary does not record an LDAP search callback.

`../scripts/ci.sh` is the canonical entry point used locally and in `.github/workflows/log4shell-ci.yml`. It builds the fixed app, starts the fixed app and canary, waits for readiness, runs the regression test, and always stops the Compose stack.
