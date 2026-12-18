"""Functional QA on a disposable local LedgerPay instance only."""
import json
import os
import urllib.error
import urllib.request
import uuid
from concurrent.futures import ThreadPoolExecutor
from decimal import Decimal
from pathlib import Path

BASE = os.environ.get("LEDGERPAY_QA_URL", "http://localhost:18081")
if BASE not in ("http://localhost:18081", "http://127.0.0.1:18081"):
    raise SystemExit("Use the disposable local demo on port 18081 only.")


def request(method, path, body=None, token=None, key=None):
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    if key:
        headers["Idempotency-Key"] = key
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(BASE + path, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=20) as res:
            return res.status, json.load(res)
    except urllib.error.HTTPError as exc:
        raw = exc.read()
        try:
            return exc.code, json.loads(raw)
        except ValueError:
            return exc.code, {}


results = []


def case(id_, fn):
    try:
        ok, evidence = fn()
        results.append({"case": id_, "verdict": "Pass" if ok else "Fail", "evidence": evidence})
    except Exception as exc:
        results.append({"case": id_, "verdict": "Blocked", "evidence": type(exc).__name__})


def check():
    status, health = request("GET", "/actuator/health")
    if status != 200 or health.get("status") != "UP":
        raise SystemExit("Local demo is not ready")
    status, login = request("POST", "/api/auth/login", {"email": "aarav@ledgerpay.in", "password": "demo1234"})
    if status != 200 or not login.get("token"):
        raise SystemExit("Demo login did not return a token")
    token = login["token"]
    status2, recipient = request("POST", "/api/auth/login", {"email": "priya@ledgerpay.in", "password": "demo1234"})
    if status2 != 200 or not recipient.get("token"):
        raise SystemExit("Recipient demo login did not return a token")
    other = recipient["token"]
    case("FCT-01", lambda: (login.get("email") == "aarav@ledgerpay.in", "200; account details and token returned"))
    def wallet(t=token):
        code, data = request("GET", "/api/wallet", token=t)
        if code != 200:
            raise ValueError("Wallet unavailable")
        return data
    before = wallet()
    case("FCT-07", lambda: (before.get("ownerEmail") == "aarav@ledgerpay.in" and before.get("currency") == "INR" and before.get("status") == "ACTIVE", "200; owner, currency and status checked"))
    unique = uuid.uuid4().hex
    def register(name="QA Demo", password="LocalDemo123", email=None):
        return request("POST", "/api/auth/register", {"name": name, "email": email or unique + "@example.invalid", "password": password})
    def registration():
        code, data = register()
        if code != 201 or not data.get("token"):
            return False, f"Registration HTTP {code}"
        w = wallet(data["token"])
        return w.get("ownerEmail") == unique + "@example.invalid", f"201; wallet created; opening balance {w.get('balance')} INR"
    case("FCT-02", registration)
    def missing_name():
        code, data = request("POST", "/api/auth/register", {"email": unique + "missing@example.invalid", "password": "LocalDemo123"})
        return code == 400 and "name" in (data.get("fieldErrors") or {}), f"HTTP {code}; name error {'name' in (data.get('fieldErrors') or {})}"
    case("FCT-03", missing_name)
    def duplicate():
        code, _ = register()
        return code == 400, f"HTTP {code} after initial registration"
    case("FCT-04", duplicate)
    def boundaries(kind):
        sizes = [1, 2, 100, 101] if kind == "name" else [5, 6, 64, 65]
        codes = []
        for n in sizes:
            email = uuid.uuid4().hex + "@example.invalid"
            code, _ = register(name="A" * n if kind == "name" else "QA Demo", password="A" * n if kind == "password" else "LocalDemo123", email=email)
            codes.append(code)
        return codes == [400, 201, 201, 400], f"Lengths {sizes}; HTTP {codes}"
    case("FCT-05", lambda: boundaries("name"))
    case("FCT-06", lambda: boundaries("password"))
    def pages():
        a, x = request("GET", "/api/wallet/transactions?page=0&size=2", token=token)
        b, y = request("GET", "/api/wallet/transactions?page=1&size=2", token=token)
        return a == b == 200 and len(x.get("content", [])) <= 2 and y.get("page") == 1 and x.get("totalElements") == y.get("totalElements"), f"HTTP {a}/{b}; pages {x.get('page')}/{y.get('page')}"
    case("FCT-08", pages)
    def filters():
        code, data = request("GET", "/api/wallet/transactions?direction=OUTGOING&status=COMPLETED&search=Priya", token=token)
        rows = data.get("content", [])
        if not rows:
            raise ValueError("No matching fixture rows")
        return code == 200 and all(r.get("direction") == "OUTGOING" and r.get("status") == "COMPLETED" and "priya" in str(r).lower() for r in rows), f"HTTP {code}; matching rows {len(rows)}"
    case("FCT-09", filters)
    key = str(uuid.uuid4())
    payload = {"recipientEmail": "priya@ledgerpay.in", "amount": 1, "description": "Local QA functional run"}
    after = wallet(other)
    def transfer(body, k=None):
        return request("POST", "/api/transfers", body, token, k or str(uuid.uuid4()))
    code, first = transfer(payload, key)
    sender_after, recipient_after = wallet(), wallet(other)
    def dec(x):
        return Decimal(str(x))
    entries = first.get("ledgerEntries", [])
    def posting_check():
        a, debit = request("GET", "/api/ledger/entries?size=100", token=token)
        b, credit = request("GET", "/api/ledger/entries?size=100", token=other)
        postings = [e for page in (debit, credit) for e in page.get("content", []) if e.get("transferReference") == first.get("reference")]
        valid = sorted((e["entryType"], dec(e["amount"])) for e in postings) == [("CREDIT", Decimal(1)), ("DEBIT", Decimal(1))]
        return code == 201 and a == b == 200 and dec(before["balance"]) - dec(sender_after["balance"]) == 1 and dec(recipient_after["balance"]) - dec(after["balance"]) == 1 and valid, f"HTTP {code}; sender {before['balance']} to {sender_after['balance']}; recipient {after['balance']} to {recipient_after['balance']}; response postings {len(entries)}; ledger postings {len(postings)}"
    case("FCT-10", posting_check)
    def failure(body, expected):
        a, b = wallet()["balance"], wallet(other)["balance"]
        status, _ = transfer(body)
        return status == expected and a == wallet()["balance"] and b == wallet(other)["balance"], f"HTTP {status}; balances checked"
    def insufficient():
        a, b = wallet()["balance"], wallet(other)["balance"]
        status, _ = transfer({**payload, "amount": 999999999})
        hist_code, hist = request("GET", "/api/wallet/transactions?status=FAILED&size=100", token=token)
        failed = [r for r in hist.get("content", []) if r.get("status") == "FAILED" and r.get("amount") == 999999999]
        ledger_code, ledger = request("GET", "/api/ledger/entries?size=100", token=token)
        refs = {r.get("reference") for r in failed}
        postings = [e for e in ledger.get("content", []) if e.get("transferReference") in refs]
        return status == 400 and hist_code == ledger_code == 200 and len(failed) == 1 and not postings and a == wallet()["balance"] and b == wallet(other)["balance"], f"HTTP {status}; failed records {len(failed)}; postings {len(postings)}; balances checked"
    case("FCT-11", insufficient)
    def amounts(values):
        a, b = wallet()["balance"], wallet(other)["balance"]
        codes = []
        for amount in values:
            body = {**payload, "amount": amount}
            if amount is None:
                del body["amount"]
            status, _ = transfer(body)
            codes.append(status)
        return all(c == 400 for c in codes) and a == wallet()["balance"] and b == wallet(other)["balance"], f"HTTP {codes}; balances checked"
    case("FCT-12", lambda: amounts([0, -1, None]))
    case("FCT-13", lambda: amounts([0.0099, 0.12345]))
    case("FCT-14", lambda: failure({"amount": 1}, 400))
    case("FCT-15", lambda: failure({**payload, "recipientEmail": unique + "absent@example.invalid"}, 404))
    case("FCT-16", lambda: failure({**payload, "recipientEmail": "aarav@ledgerpay.in"}, 400))
    def replay():
        status, data = transfer(payload, key)
        same = data.get("reference") == first.get("reference")
        return status == 201 and same and wallet()["balance"] == sender_after["balance"] and wallet(other)["balance"] == recipient_after["balance"], f"HTTP {status}; same reference {same}; balances checked"
    case("FCT-17", replay)
    def conflict():
        a, b = wallet()["balance"], wallet(other)["balance"]
        status, _ = transfer({**payload, "amount": 2}, key)
        return status == 409 and a == wallet()["balance"] and b == wallet(other)["balance"], f"HTTP {status}; balances checked"
    case("FCT-18", conflict)
    def detail():
        list_status, history = request("GET", "/api/transfers?size=20", token=token)
        status, data = request("GET", "/api/transfers/" + str(first["id"]), token=token)
        found = any(r.get("reference") == first.get("reference") for r in history.get("content", []))
        return list_status == status == 200 and found and data.get("reference") == first.get("reference"), f"History HTTP {list_status}; detail HTTP {status}; history contains reference {found}"
    case("FCT-19", detail)
    def ledger():
        a, page = request("GET", "/api/ledger/entries?size=100", token=token)
        b, summary = request("GET", "/api/ledger/summary", token=token)
        entry = next(e for e in page["content"] if e.get("transferReference") == first["reference"])
        c, detail = request("GET", "/api/ledger/entries/" + str(entry["id"]), token=token)
        rows = page["content"]
        debits = sum((dec(e["amount"]) for e in rows if e["entryType"] == "DEBIT"), Decimal(0))
        credits = sum((dec(e["amount"]) for e in rows if e["entryType"] == "CREDIT"), Decimal(0))
        return a == b == c == 200 and detail.get("id") == entry["id"] and len(rows) == summary.get("entryCount") and debits == dec(summary["totalDebits"]) and credits == dec(summary["totalCredits"]), f"HTTP {a}/{b}/{c}; count {len(rows)}; totals compared"
    case("FCT-20", ledger)
    def minimum():
        status, _ = transfer({**payload, "amount": 0.01})
        return status == 201, f"Minimum amount HTTP {status}"
    case("FCT-13-BOUNDARY", minimum)
    def concurrent():
        a, b = dec(wallet()["balance"]), dec(wallet(other)["balance"])
        with ThreadPoolExecutor(max_workers=2) as pool:
            responses = list(pool.map(lambda _: transfer({**payload, "amount": 2}), range(2)))
        refs = {body.get("reference") for status, body in responses if status == 201}
        ca, la = request("GET", "/api/ledger/entries?size=100", token=token)
        cb, lb = request("GET", "/api/ledger/entries?size=100", token=other)
        posts = [e for page in (la, lb) for e in page.get("content", []) if e.get("transferReference") in refs]
        end_a, end_b = dec(wallet()["balance"]), dec(wallet(other)["balance"])
        return all(status == 201 for status, _ in responses) and len(refs) == 2 and a - end_a == 4 and end_b - b == 4 and ca == cb == 200 and len(posts) == 4, f"HTTP {[s for s, _ in responses]}; references {len(refs)}; postings {len(posts)}; sender {a} to {end_a}; recipient {b} to {end_b}"
    case("FCT-21", concurrent)


check()
print(json.dumps(results, indent=2))
Path(__file__).with_name("local-functional-results.json").write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
