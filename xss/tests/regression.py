import os

import urllib.parse

import urllib.request



base_url = os.environ.get("XSS_BASE_URL", "http://127.0.0.1:3000")

payload = '<img src=x onerror="document.title=\'XSS EXECUTED\'">'

query = urllib.parse.urlencode({"q": payload})



with urllib.request.urlopen(f"{base_url}/search?{query}") as response:

    body = response.read().decode()



if payload in body:

    raise SystemExit("FAIL: raw XSS payload was returned")



if "&lt;img" not in body:

    raise SystemExit("FAIL: payload was not escaped")



print("PASS: reflected XSS payload is escaped")