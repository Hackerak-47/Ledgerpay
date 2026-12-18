# LedgerPay Feature and Requirement Checklist

Initial code-based inventory. “Observed” means directly seen in source/documentation; runtime behavior still requires execution.

| ID | Feature | API route(s) | Current understanding | Status / open question |
|---|---|---|---|---|
| F-01 | Login | `POST /api/auth/login` | Email and password are required; email format is validated. Successful response is designed to return a bearer token and account details. | One attempt reported as HTTP 200; body/token confirmation pending. |
| F-02 | Registration | `POST /api/auth/register` | Name, email, and password required; password length 6–64; duplicate email is checked. | Intended initial wallet balance is unclear: README says zero, `AuthService` sets ₹500. |
| F-03 | Current user | `GET /api/auth/me` | Returns signed-in user's email and authorities. | Runtime and authorization behavior not checked. |
| F-04 | Wallet | `GET /api/wallet` | Retrieves the authenticated user's wallet. | Runtime, balance, and ownership isolation not checked. |
| F-05 | Wallet transactions | `GET /api/wallet/transactions` | Paged history with optional search, direction, and status filters. | Filter behavior not checked. |
| F-06 | Create transfer | `POST /api/transfers` | Requires recipient email and amount; optional description and `Idempotency-Key`. Transfer request validates email and positive amount. | Success, failures, replay, and ledger effects not checked manually. |
| F-07 | Transfer history/detail | `GET /api/transfers`, `GET /api/transfers/{id}` | Lists transfers or retrieves a transfer by ID for the authenticated user. | Paging and cross-user access not checked. |
| F-08 | Ledger entries | `GET /api/ledger/entries`, `GET /api/ledger/entries/{id}` | Lists entries (optional page, size, transferId filters) or retrieves one entry. | Runtime and cross-user access not checked. |
| F-09 | Ledger summary | `GET /api/ledger/summary` | Retrieves a ledger summary for the authenticated user. | Runtime not checked. |
| F-10 | Health | `GET /actuator/health` | Health endpoint is permitted without authentication. | User previously supplied an earlier `UP` observation; not rechecked in this session. |

## Authentication and authorization distinction

Authentication confirms identity, for example login. Authorization controls which protected resources that identity can access. Security configuration permits `/api/auth/**` and `/actuator/health`; other routes require authentication. Whether a user can access another user's transfer/ledger IDs must be verified with separate accounts.

## Demo test accounts

README and seed data document five demo emails: `aarav@ledgerpay.in`, `priya@ledgerpay.in`, `rohan@ledgerpay.in`, `neha@ledgerpay.in`, and `vikram@ledgerpay.in`. README documents `demo1234` as their password. Use only in the local demo environment.
