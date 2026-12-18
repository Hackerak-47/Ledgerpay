# Local functional execution report

The latest run used Spring Boot's local profile, an in-memory H2 database and the Python HTTP runner. No Render requests or PostgreSQL queries were executed. The runner uses synthetic local accounts and changes local balances. Results are in [local-functional-results.json](local-functional-results.json).

| Case | Observed result | Verdict |
|---|---|---|
| FCT-01 | Login 200, account and token returned | Pass |
| FCT-02 | Registration 201, wallet created with INR 500 | Pass for creation; opening balance requirement open |
| FCT-03 | 400 with name field error | Pass |
| FCT-04 | Repeat registration 400 | Pass |
| FCT-05 | Name lengths 1, 2, 100, 101 returned 400, 201, 201, 400 | Pass |
| FCT-06 | Password lengths 5, 6, 64, 65 returned 400, 201, 201, 400 | Pass |
| FCT-07 | 200, owner, INR and ACTIVE matched | Pass |
| FCT-08 | Pages 0 and 1 returned 200 with consistent counts | Pass |
| FCT-09 | Two outgoing completed records matched the Priya search | Pass for sampled filter |
| FCT-10 | 201, balances 67800 to 67799 and 48700 to 48701; ledger endpoint returned two matching postings | Pass for movement; creation response omitted entries, BUG-002 |
| FCT-11 | 400, balances unchanged, one failed record and no postings | Pass |
| FCT-12 | Zero, negative and missing amount returned 400, balances unchanged | Pass |
| FCT-13 | 0.0099 and five decimal places returned 400; 0.01 returned 201 | Pass |
| FCT-14 | Missing recipient returned 400, balances unchanged | Pass |
| FCT-15 | Unknown recipient returned 404, balances unchanged | Pass |
| FCT-16 | Same wallet returned 400, balances unchanged | Pass |
| FCT-17 | Retry 201, same reference, balances unchanged | Pass for duplicate prevention, RQ-002 |
| FCT-18 | Changed amount with same key returned 409, balances unchanged | Pass |
| FCT-19 | History and detail returned 500 | Fail, BUG-001 |
| FCT-20 | Ledger list, detail and summary returned 200; count and totals matched | Pass |
| FCT-21 | Two local requests returned 201, two references, four postings; balances moved by INR 4 each | Pass in latest run |

The runner emits a separate result for the accepted minimum in FCT-13, giving 22 result rows. The FCT-10 runner checks postings through the ledger endpoint and records the empty creation response separately. An earlier concurrency run failed an aggregate assertion without recording balances, so its cause remains unknown. The latest run recorded sender 67798.99 to 67794.99 and recipient 48701.01 to 48705.01.

Run with a fresh disposable local instance on port 18081 using `python QA-Documentation/run-functional-qa.py`. The script writes the JSON result file. PostgreSQL checks remain unexecuted. Results do not establish production readiness.
