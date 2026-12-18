# LedgerPay Manual Test Plan (Draft)

## Objective

Practice a small, evidence-based manual QA cycle for LedgerPay's wallet and payment API. Validate observed behavior against requirements or code-derived expectations, and keep unverified expectations marked as questions.

## Scope discovered so far

- Authentication: login, registration, current-user lookup.
- Wallet: wallet lookup and paged transaction history.
- Transfers: create transfer, list transfers, retrieve a transfer.
- Ledger: list entries, retrieve an entry, view summary.
- Authorization: protected routes require authentication; user-to-user data isolation remains to be checked.
- Data consistency: wallet balance, transfer record, and debit/credit ledger entries remain to be checked manually.

## Environment

- API base URL supplied for local use: `http://localhost:8080`.
- Health endpoint: `GET /actuator/health`.
- Database: project documents PostgreSQL 16; a local in-memory H2 profile also exists. The active profile/database has not yet been verified for this training run.
- Client: Postman.

## Out of scope for the current activity

No production deployment, load test, security penetration test, or real-money integration is included in this manual exercise.

## Approach and entry criteria

Proceed one activity at a time. Before recording a pass, capture the actual response and compare it with the expected result. For a transfer test, use only seeded demo accounts and confirm the environment is local and disposable before sending money.

## Known requirement question

The README says registration creates a zero-balance wallet, but the current `AuthService` source assigns ₹500. Confirm the intended requirement and observe the runtime before reporting a defect.

## Risks / constraints

- `localhost` is reachable only from the same computer; it is not a public live URL.
- Database seed state may differ between PostgreSQL and the local H2 profile.
- Never include passwords or bearer tokens in committed evidence.
