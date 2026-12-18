# LedgerPay Test Execution Report

## Run log

| Run | Case | Date | Environment | Actual result | Verdict |
|---|---|---|---|---|---|
| 1 | TC-AUTH-001 | 2026-12-18 (reported) | Postman; learner supplied local URL `http://localhost:8080`; active profile not confirmed | Learner reported HTTP `200 OK`; response details/token not yet verified from redacted evidence. | In progress; not counted as pass yet. |
| 2 | TC-WALLET-001 | 2026-12-18 (reported) | Postman; local API; bearer token from login | Learner reports HTTP `200 OK`; response showed wallet ID `1`, `INR`, `ACTIVE`, and owner email. Balance value and exact owner email were not captured clearly. | Partial pass: protected wallet retrieval worked; identity/balance detail check pending. |
| 3 | TC-AUTH-002 | 2026-12-18 | — | Learner chose to skip the prepared invalid-email case; it was not executed. | Deferred by learner; not counted. |
| 4 | TC-AUTH-003 | 2026-12-18 | — | Learner chose to skip the prepared short-password case; it was not executed. | Deferred by learner; not counted. |
| 5 | TC-WALLET-002 | — | Local API; Postman; no auth | Not run or confirmed. | Status needs clarification: “no auth” may refer to the login request setup or a wallet request without a token. |
| 6 | TC-TRANSFER-001 | 2026-12-18 | Spring Boot local profile, in-memory H2, PowerShell HTTP requests | Health UP; 201; Aarav 67800 → 67799, Priya 48700 → 48701 INR; one debit and one credit of 1 INR matched the reference. | Pass (local H2). |
| 7 | TC-TRANSFER-002 | 2026-12-18 | Same local H2 run, identical request and key | 201; same reference; balances remained 67799 and 48701 INR. | Pass for duplicate prevention; HTTP status contract remains open (RQ-002). |

## Metrics

Two script-observed transfer cases passed their functional checks. Learner-reported and deferred cases are tracked separately. The suite is incomplete, so a project-wide pass rate would be misleading.

The checks used `run-local-functional-check.ps1` against a disposable H2 instance. The script was corrected after an initial ledger lookup filtered on a field absent from the response. The rerun found the matching entries. PostgreSQL behavior was not verified in this run.
