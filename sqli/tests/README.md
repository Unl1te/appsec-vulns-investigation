# Regression tests (SQLi)

`test_sqli.py` runs the two exploits against a running instance and checks that
no unauthorized data is returned. By default it targets the fixed app
(`http://127.0.0.1:8082`); set `BASE_URL` to point elsewhere.

- Against the **fixed** app: all three tests pass.
- Against the **vulnerable** app: the two injection tests fail (the exploits succeed).

The tests are executed in CI by `scripts/ci.sh` via `scripts/regression.sh`.
