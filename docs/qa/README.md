# LedgerPay Manual QA Training

This folder records the manual QA work performed against LedgerPay. Results are recorded only after the tester observes them. Redact bearer tokens, passwords, and other secrets from screenshots and reports.

## Current status

- Phase 1, application understanding: initial feature/API map drafted; learner review is in progress.
- Phase 2, environment and test data: not started.
- Manual execution: learner reported login HTTP `200 OK` and wallet HTTP `200 OK` with a bearer token; wallet retrieval is a partial pass pending exact owner-email confirmation. Invalid-email and short-password cases are deferred by learner; unauthenticated wallet check is unconfirmed.
- Local H2 functional checks passed for transfer balances, matching debit and credit entries, and duplicate prevention on retry. These were observed via a PowerShell HTTP script, not Postman. See the execution report for scope and evidence.
- Current suite: 5 documented API cases; only the two learner-reported requests have been attempted, and the wallet result is recorded as partial.
- Defects: no confirmed defect reports yet. See the open requirement question in the feature checklist.

## Deliverables

- [Test plan](test-plan.md)
- [Feature checklist](feature-checklist.md)
- [Test cases](test-cases.md)
- [Execution report](test-execution.md)
- [Defect reports](defect-reports.md)
- [Regression suite](regression-suite.md)
- [Final QA summary](final-summary.md) (to be completed after execution)
- [Postman collection](postman/LedgerPay Manual QA.postman_collection.json)

## Evidence handling

Record request method and URL, non-secret headers, request body with passwords masked, status code, response fields with tokens masked, and date/time. Do not commit real credentials, JWTs, or personal data.
