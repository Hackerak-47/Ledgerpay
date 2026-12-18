## Case execution sheets

Use the case ID above to link each result to its evidence. All sheets start with no observed result unless the execution report records a run.

### FCT-01 — Login

| Field | Details |
|---|---|
| Preconditions | Existing local demo user |
| Steps | POST /api/auth/login with valid demo credentials |
| Expected | 200 and account fields |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-02 — Registration

| Field | Details |
|---|---|
| Preconditions | Unique synthetic email |
| Steps | POST /api/auth/register with valid name, email and password; retrieve wallet |
| Expected | 201 and one new wallet; opening balance requires clarification |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-03 — Missing name

| Field | Details |
|---|---|
| Preconditions | Unique synthetic email |
| Steps | POST /api/auth/register without name |
| Expected | 400 with name field error |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-04 — Duplicate registration

| Field | Details |
|---|---|
| Preconditions | Create a local synthetic account first |
| Steps | Repeat registration with the same email |
| Expected | 400; no second account |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-05 — Name length

| Field | Details |
|---|---|
| Preconditions | Fresh local database and unique emails |
| Steps | Submit names of 1, 2, 100 and 101 characters separately |
| Expected | 1 and 101 rejected, 2 and 100 accepted |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-06 — Password length

| Field | Details |
|---|---|
| Preconditions | Fresh local database and unique emails |
| Steps | Submit passwords of 5, 6, 64 and 65 characters separately |
| Expected | 5 and 65 rejected, 6 and 64 accepted |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-07 — Wallet balance

| Field | Details |
|---|---|
| Preconditions | Signed in to local demo account |
| Steps | GET /api/wallet and compare owner and balance to local record |
| Expected | 200 with matching owner and balance |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-08 — History paging

| Field | Details |
|---|---|
| Preconditions | Demo account with seeded history |
| Steps | GET /api/wallet/transactions?page=0&size=2 then page=1 |
| Expected | At most two per page and consistent page metadata |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-09 — History filters

| Field | Details |
|---|---|
| Preconditions | Demo account with incoming and outgoing transfers |
| Steps | GET /api/wallet/transactions with direction=INCOMING, status=COMPLETED and search term |
| Expected | Returned records match filters and metadata |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-10 — Transfer

| Field | Details |
|---|---|
| Preconditions | Two local demo accounts with recorded balances |
| Steps | POST /api/transfers for INR 1 with a new key; retrieve both wallets and ledger entries |
| Expected | 201, sender minus 1, recipient plus 1, one debit and one credit |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-11 — Insufficient funds

| Field | Details |
|---|---|
| Preconditions | Record local sender and recipient balances |
| Steps | POST /api/transfers for more than sender balance; inspect history and ledger |
| Expected | 400, balances unchanged, failed record without postings |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-12 — Amount partitions

| Field | Details |
|---|---|
| Preconditions | Local demo wallets |
| Steps | POST /api/transfers separately with 0, -1 and missing amount |
| Expected | 400 for each and no balance change |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-13 — Amount boundaries

| Field | Details |
|---|---|
| Preconditions | Local demo wallets and fresh keys |
| Steps | Submit 0.0099, 0.01 and a value with five decimal places separately |
| Expected | Only 0.01 accepted if funds suffice |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-14 — Missing recipient

| Field | Details |
|---|---|
| Preconditions | Local demo sender |
| Steps | POST /api/transfers without recipientEmail |
| Expected | 400 with recipient field error |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-15 — Unknown recipient

| Field | Details |
|---|---|
| Preconditions | Local demo sender and unused synthetic email |
| Steps | POST /api/transfers to the unused email |
| Expected | 404 and no balance change |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-16 — Same wallet

| Field | Details |
|---|---|
| Preconditions | Local demo sender |
| Steps | POST /api/transfers to the sender's own email |
| Expected | 400 and no balance change |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-17 — Retry

| Field | Details |
|---|---|
| Preconditions | Successful local transfer and saved key |
| Steps | Repeat identical body and key; compare references, balances and ledger |
| Expected | Same reference and no extra posting or balance movement |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-18 — Changed request with same key

| Field | Details |
|---|---|
| Preconditions | Successful local transfer and saved key |
| Steps | Repeat key with a changed amount |
| Expected | 409 and no additional posting |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-19 — Transfer detail

| Field | Details |
|---|---|
| Preconditions | Local user with transfer history |
| Steps | GET /api/transfers then GET /api/transfers/{id} using a returned ID |
| Expected | 200 and matching reference, amount and status |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-20 — Ledger summary

| Field | Details |
|---|---|
| Preconditions | Local account with ledger history |
| Steps | GET /api/ledger/entries, retrieve an entry by ID, then GET /api/ledger/summary |
| Expected | Entry matches and totals agree with all pages of entries |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |

### FCT-21 — Concurrent local transfers

| Field | Details |
|---|---|
| Preconditions | Dedicated disposable database and agreed controlled run |
| Steps | Record balances and run a bounded pair of local transfers, then inspect all postings |
| Expected | Balances and postings reconcile after both outcomes |
| Actual and evidence | See execution report for observed cases. Otherwise pending. |
| Verdict | See execution report |
| Defect reference | Record only if a discrepancy is confirmed |
