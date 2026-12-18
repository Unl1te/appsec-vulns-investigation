import os, requests

# Target the FIXED app by default; override with BASE_URL for the vulnerable one.
BASE = os.environ.get("BASE_URL", "http://127.0.0.1:8082")

def search(payload):
    return requests.get(BASE, params={"name": payload}, timeout=8).text

def test_normal_search_works():
    # The app must still work for a normal username.
    assert "alice@example.com" in search("alice")

def test_or_injection_blocked():
    # ' OR '1'='1 must NOT dump other users.
    body = search("' OR '1'='1")
    assert "bob@example.com" not in body
    assert "admin@example.com" not in body

def test_union_password_leak_blocked():
    # UNION attack must NOT leak the admin password.
    body = search("' UNION SELECT username, password FROM users -- ")
    assert "SuperSecretAdminPass" not in body
