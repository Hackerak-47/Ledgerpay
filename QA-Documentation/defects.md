# Defect reports and requirement questions

## BUG-001 — Transfer history and detail return HTTP 500

| Field | Observation |
|---|---|
| Environment | Local Spring Boot profile with H2, Java 21 |
| Preconditions | Sign in as a seeded demo user and create a local transfer |
| Steps | GET `/api/transfers`, then GET `/api/transfers/{id}` using the created transfer ID |
| Expected | HTTP 200 and the matching transfer details |
| Actual | Both requests returned 500 on repeated local runs. Server log reported `LazyInitializationException` for `Transfer.ledgerEntries` outside a session |
| Severity | High, because transfer history and detail are unavailable |
| Priority | High for review, given the user-facing impact |
| Evidence | FCT-19 in [results](local-functional-results.json) and [execution report](execution-report.md) |
| Status | Open, no application changes made |

## BUG-002 — Created transfer response has no ledger entries

| Field | Observation |
|---|---|
| Environment | Local Spring Boot profile with H2 |
| Preconditions | Two seeded demo wallets with sufficient balance |
| Steps | POST a transfer of INR 1, inspect `ledgerEntries`, then GET ledger entries for both wallets and match the reference |
| Expected | Transfer response includes the debit and credit represented by its ledgerEntries field |
| Actual | HTTP 201 with an empty ledgerEntries list. Separate ledger requests returned one matching debit and one matching credit; balances moved correctly |
| Severity | Medium, because the response omits posting details while the underlying ledger was visible |
| Priority | Medium, pending contract review |
| Evidence | FCT-10 in [results](local-functional-results.json) |
| Status | Open, no application changes made |

## Requirement questions

| Reference | Observation | Status |
|---|---|---|
| RQ-001 | README describes zero opening balance; local registration returned INR 500 | Confirm intended requirement |
| RQ-002 | README describes replay 200; local retry returned 201 with unchanged balances | Confirm response contract |

## Defect report template

| Field | Enter |
|---|---|
| ID and title | Unique ID and concise description |
| Environment | Profile, database, build or commit |
| Preconditions | Disposable data and starting state |
| Reproduction steps | Numbered requests and inputs with secrets removed |
| Expected | Agreed requirement and source |
| Actual | Observed status, response and state |
| Severity and priority | Impact and urgency with rationale |
| Evidence | Redacted response or SQL output |
| Status and retest | Open, fixed, retest result and date |
