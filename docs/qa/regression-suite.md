# LedgerPay Regression Suite (Draft)

Cases will be added after their first execution. No regression case is marked passed yet.

| Case | Critical flow | Current status |
|---|---|---|
| TC-AUTH-001 | Demo user login returns an authenticated session | In progress; response evidence pending |
| TC-AUTH-002 | Registration rejects invalid email | Deferred by learner; not executed |
| TC-AUTH-003 | Registration rejects too-short password | Deferred by learner; not executed |
| TC-WALLET-001 | Authenticated wallet lookup returns the signed-in user's wallet | Partial pass reported; verify owner email against login |
| TC-WALLET-002 | Wallet route rejects request without a token | Not run |
| TC-TRANSFER-001 | Successful transfer updates sender, recipient, and balanced ledger entries | Passed in local H2 run |
| TC-TRANSFER-002 | Repeating an identical idempotent transfer request does not move money twice | Passed functional check in local H2 run; status contract open |
| Future | User cannot access another user's protected transfer/ledger data | Not run |
