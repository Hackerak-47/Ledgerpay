# Functional scenarios and detailed test cases

These are planned cases unless the execution report identifies an observed run. Use a disposable local database for registration and transfer cases. Capture response fields and relevant balances. The expectations below come from source inspection and should be reviewed against product requirements.

| ID | Scenario and preconditions | Request or steps | Expected outcome |
|---|---|---|---|
| FCT-01 | Login with existing local demo account | POST login with the account email and password | 200, account details and session token |
| FCT-02 | Register a new synthetic account | POST register with unique email, name and valid password | 201, new account and wallet; verify opening balance against agreed requirement |
| FCT-03 | Missing registration name | POST register with email and password only | 400, name field error; no new account |
| FCT-04 | Duplicate registration | Register once locally, then submit same email | 400 per service source; no second account |
| FCT-05 | Registration name boundary | Submit names of 1, 2, 100, 101 characters with distinct local emails | 1 and 101 rejected; 2 and 100 accepted if other fields valid |
| FCT-06 | Password boundary | Submit lengths 5, 6, 64, 65 with distinct local emails | 5 and 65 rejected; 6 and 64 accepted if other fields valid |
| FCT-07 | Wallet retrieval | Sign in locally, GET wallet | Owner, currency, status and balance match local record |
| FCT-08 | Wallet history | GET wallet transactions with page 0 and size 2 | At most two items, correct pagination metadata |
| FCT-09 | History filters | GET transactions with direction INCOMING or OUTGOING, status COMPLETED and search term | Returned items match applicable filters; check pagination after filtering |
| FCT-10 | Valid transfer | Record both local balances, POST 1 INR to another demo user | 201; sender decreases by 1, recipient increases by 1, matching debit and credit |
| FCT-11 | Insufficient funds | Send more than sender balance to another local demo user | 400; balances unchanged; failed transfer recorded, no ledger postings |
| FCT-12 | Amount partition | Submit zero, negative and missing amount separately | 400 validation errors, no balance change |
| FCT-13 | Amount boundary | Submit 0.0099, 0.01 and a value with five decimal places | Below minimum and excess precision rejected; 0.01 accepted if funds suffice |
| FCT-14 | Missing recipient | Omit recipientEmail from transfer body | 400 field error, no balance change |
| FCT-15 | Unknown recipient | Use a valid-format email absent from local seed data | 404, balances unchanged |
| FCT-16 | Same wallet | Transfer to the sender's own email | 400, balances unchanged |
| FCT-17 | Repeat transfer | Repeat a successful local request with identical key and body | Same reference, no additional balance movement or ledger entries |
| FCT-18 | Reuse key with different amount | After a successful local transfer, reuse key with changed amount | 409; no additional posting |
| FCT-19 | Transfer detail and history | GET transfers and then GET the returned numeric ID | Matching reference, amount and status |
| FCT-20 | Ledger details and summary | GET entries, entry ID and summary for local user | Entry fields match; totals and count agree with that wallet's entries |
| FCT-21 | Concurrent local transfers | Plan a controlled local run with dedicated disposable data | Verify total balances and matching postings; execution deferred until an isolated run is arranged |

For each case, save the request method and path, sanitized response, relevant before and after values, and a verdict. Accepted registration boundary cases create local records. Use a fresh local instance for repeat runs.
