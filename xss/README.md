# XSS lab: fixed version

This folder contains the fixed version of the reflected-XSS lab. It runs only on
localhost and is intended for coursework and security testing.

## Run the fixed version

From this folder:

```bash
docker compose up -d --build
python3 tests/regression.py
```

Open <http://127.0.0.1:3000/search> in a browser. Enter this harmless test payload:

```html
<img src=x onerror="document.title='XSS EXECUTED'">
```

The fixed application displays the payload as text. It must not change the browser
title. Stop the container when finished:

```bash
docker compose down
```

The original vulnerable behavior is documented below for comparison. Do not expose
the vulnerable build to the public internet.

## Run the vulnerable copy

The original source is in `vulnerable/` and listens on port 3001.

```bash
cd vulnerable
docker compose up -d --build
python3 tests/poc.py
```

Open <http://127.0.0.1:3001/search>, submit the payload, and observe the title
change to `XSS EXECUTED`. Stop it with:

```bash
docker compose down
```

## Checks and scans

The fixed service regression test is run by `scripts/ci.sh` and the workflow in
the repository root at `.github/workflows/xss-ci.yml`.

Saved scan results are in `scans/` and `semgrep-fixed.json`.

```bash
docker run --rm -v "$PWD:/src" semgrep/semgrep semgrep scan --config auto --json --output /src/semgrep-fixed.json /src
trivy image --format json --output scans/trivy-fixed.json zirobit/xss-demo:fixed
```

