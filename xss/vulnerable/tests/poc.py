"""Controlled local proof-of-concept for the intentionally vulnerable build."""

import os
import urllib.parse
import urllib.request

base_url = os.environ.get("XSS_BASE_URL", "http://127.0.0.1:3001")
payload = '<img src=x onerror="document.title=\'XSS EXECUTED\'">'
query = urllib.parse.urlencode({"q": payload})

with urllib.request.urlopen(f"{base_url}/search?{query}") as response:
    body = response.read().decode()

if payload not in body:
    raise SystemExit("FAIL: vulnerable response did not contain the raw payload")

print("PASS: vulnerable response contains raw HTML payload")
