# LedgerPay Manual Test Cases

Test case detail is added as each activity is taught. Do not infer a pass from expected behavior alone.

## TC-AUTH-001 — Login with documented demo account

- **Objective:** Check successful authentication with a seeded demo account.
- **Priority:** High
- **Type:** Positive API test
- **Preconditions:** Local API available at `http://localhost:8080`; the selected demo account exists in the active database.
- **Request:** `POST /api/auth/login`; JSON body with the demo email and password. Use Postman Authorization = **No Auth** for this endpoint.
- **Expected:** HTTP `200 OK`; response contains a bearer token and account details, as implemented by `AuthService`.
- **Actual:** Learner reported HTTP `200 OK`; response body and whether a token was returned are not yet confirmed.
- **Result:** In progress (evidence incomplete).
- **Evidence to capture:** Status code and redacted response summary; never save the token or password in evidence.

## TC-WALLET-001 — Retrieve wallet using login token

- **Objective:** Confirm that a valid bearer token can access the authenticated user's wallet.
- **Priority:** High
- **Type:** Positive API / authentication check (read-only)
- **Preconditions:** TC-AUTH-001 returned a token; local API available at `http://localhost:8080`.
- **Request:** `GET /api/wallet`; Authorization = Bearer Token; provide the token value only (Postman adds the `Bearer` prefix).
- **Expected:** HTTP `200 OK`; JSON contains `id`, `currency`, `balance`, `status`, `ownerName`, and `ownerEmail`. The email should match the login account.
- **Actual:** Learner reports HTTP `200 OK`, wallet ID `1`, currency `INR`, status `ACTIVE`, and an owner email in the response. The spoken balance amount and exact owner email were unclear, so those values are not copied into the record.
- **Result:** Partial pass for authenticated wallet retrieval; owner-to-login match and exact balance still need confirmation if validating account data.
- **Evidence to capture:** Status code and redacted JSON fields; no token.

## TC-AUTH-002 — Registration rejects invalid email format

- **Objective:** Check that registration rejects an email value without valid email format.
- **Priority:** Medium
- **Type:** Negative API / validation
- **Preconditions:** Local API available; use Postman Authorization = **No Auth**.
- **Request:** `POST /api/auth/register` with name `QA Invalid Email`, email `plain-text`, and a password meeting the length requirement.
- **Expected:** HTTP `400 Bad Request` with an email field validation error; no account should be created.
- **Actual:** Not yet observed.
- **Result:** Not run.
- **Evidence to capture:** Status and redacted error fields.

## TC-AUTH-003 — Registration rejects password shorter than minimum

- **Objective:** Check the documented code rule that registration password length is at least 6 characters.
- **Priority:** Medium
- **Type:** Negative API / boundary validation
- **Preconditions:** Local API available; use Postman Authorization = **No Auth**.
- **Request:** `POST /api/auth/register` with a valid-looking unique email and password `12345` (5 characters).
- **Expected:** HTTP `400 Bad Request` with a password field validation error; no account should be created.
- **Actual:** Not yet observed.
- **Result:** Not run.
- **Evidence to capture:** Status and redacted error fields.

## TC-WALLET-002 — Wallet request without token is rejected

- **Objective:** Check that a protected wallet endpoint refuses a request without authentication.
- **Priority:** High
- **Type:** Negative API / authorization
- **Preconditions:** Local API available; Postman Authorization = **No Auth** and no manually added Authorization header.
- **Request:** `GET /api/wallet`.
- **Expected:** HTTP `401 Unauthorized` based on the security configuration requiring authentication for this route.
- **Actual:** Not yet observed.
- **Result:** Not run.
- **Evidence to capture:** Status and redacted error body.

## TC-TRANSFER-001 — Transfer ₹1 from Aarav to Priya

- **Objective:** Verify a normal transfer changes both wallet balances and creates a transfer with balanced ledger entries.
- **Priority:** High
- **Type:** Positive API / financial calculation
- **Preconditions:** Local demo environment confirmed; sender and recipient are demo users; record exact starting balances for both wallets; use Aarav's bearer token.
- **Request:** `POST /api/transfers`, recipient `priya@ledgerpay.in`, amount `1.00`, description `QA manual idempotency check`, with a new unique `Idempotency-Key`.
- **Expected:** HTTP `201 Created`; successful transfer response has a reference. Sender decreases by ₹1.00, recipient increases by ₹1.00, and corresponding ledger debit and credit are both ₹1.00.
- **Actual:** Local H2 demo returned 201. Aarav's balance changed from INR 67,800 to 67,799 and Priya's from INR 48,700 to 48,701. Ledger lookup returned one debit and one credit of INR 1 for the transfer reference.
- **Result:** Pass in the local H2 demo, observed through the API using a PowerShell script.
- **Evidence to capture:** Redacted response/reference, before/after balances, and ledger entry values. No bearer token.

## TC-TRANSFER-002 — Retry the same transfer with the same idempotency key

- **Objective:** Verify that retrying the exact request does not move money twice.
- **Priority:** High
- **Type:** Positive API / idempotency
- **Preconditions:** TC-TRANSFER-001 completed successfully; retain the same sender token, request body, and `Idempotency-Key`.
- **Request:** Click Send again on the exact same Postman request without changing its body or `Idempotency-Key`.
- **Expected:** Same transfer reference and no additional balance movement or extra ledger entries. Current controller source returns `201 Created` for every successful call; README describes `200 OK` for a replay, so the expected replay status requires requirement clarification.
- **Actual:** Retry returned 201 and the same reference. Both balances remained unchanged after retry. The README describes 200 for replay.
- **Result:** Pass for duplicate prevention in the local H2 demo; replay HTTP status remains an open contract question (RQ-002).
- **Evidence to capture:** Both response references/statuses and before/after retry balances; no bearer token.
