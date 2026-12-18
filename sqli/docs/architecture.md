# Architecture — SQLi module

Two builds of the same small Flask app share one PostgreSQL database seeded by
`init.sql`. The vulnerable build concatenates user input into the SQL query; the
fixed build uses a parameterized query. Both expose a `/` search page and a
`/health` endpoint.

```
            +-------------------+
 user ----> | vulnerable :8081  | ---+
            +-------------------+    |
                                     v
            +-------------------+   +------------------+
 user ----> |   fixed  :8082    |-->|  PostgreSQL (db) |
            +-------------------+   +------------------+
```

- `vulnerable` runs only under the Compose `demo` profile (for the PoC and scans).
- `fixed` is the default service and is what CI builds, starts and tests.
- All services share the `sqli-lab` Docker network, which the DAST scan joins.
