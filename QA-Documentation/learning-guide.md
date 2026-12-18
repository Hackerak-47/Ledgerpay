# LedgerPay manual QA learning guide

## Project overview

LedgerPay is a wallet application. Users can register, sign in, view their wallet and history, and transfer INR to another wallet. A transfer changes two balances and creates a debit and credit in the ledger.

The backend uses Java, Spring Boot, Spring Data JPA and PostgreSQL. Flyway applies database migrations. The frontend uses React, TypeScript and Vite. The local profile uses an in-memory H2 database for disposable practice.

## Where to look

| File or folder | What to learn |
|---|---|
| `backend/src/main/java/com/ledgerpay/controller/` | Maps HTTP methods and paths to application operations |
| `backend/src/main/java/com/ledgerpay/service/` | Implements registration, wallet lookup, transfers and ledger calculations |
| `backend/src/main/java/com/ledgerpay/dto/` | Defines request and response fields and input limits |
| `backend/src/main/java/com/ledgerpay/entity/` | Describes users, wallets, transfers, entries and flags |
| `backend/src/main/resources/db/migration/` | Defines PostgreSQL tables and demo data |
| `backend/src/main/resources/application-local.properties` | Configures the disposable local database |
| `frontend/src/pages/` and `frontend/src/api/` | Shows user screens and the API calls they make |
| `backend/src/test/` | Existing automated backend tests |
| `QA-Documentation/test-plan.md` | Scope, environment and entry and exit criteria |
| `QA-Documentation/features.md` | Feature checklist and architecture |
| `QA-Documentation/api-inventory.md` | Routes, inputs and response fields |
| `QA-Documentation/test-cases.md` and `case-sheets.md` | Scenarios, steps and expected results |
| `QA-Documentation/test-data.md` | Local demo accounts and starting balances |
| `QA-Documentation/execution-report.md` and `local-functional-results.json` | Observed outcomes and verdicts |
| `QA-Documentation/defects.md` | Reproduction steps, impact and open questions |
| `QA-Documentation/regression.md` | Critical cases to repeat after changes |
| `QA-Documentation/postgres-checks.sql` | Read-only queries for a dedicated local QA database |
| `QA-Documentation/LedgerPay Functional QA.postman_collection.json` | Importable API requests |
| `QA-Documentation/run-functional-qa.py` | Repeatable local HTTP checks that change disposable demo data |
| `QA-Documentation/final-summary.md` | Results and remaining limitations |
| `docs/qa/` | Earlier training notes and the first Postman collection |

## API walkthrough

| Method and route | Purpose | What to compare |
|---|---|---|
| GET `/actuator/health` | Check service availability | Health status |
| POST `/api/auth/register` | Create a local account and wallet | Status, account and opening balance |
| POST `/api/auth/login` | Sign in | Status and account details |
| GET `/api/auth/me` | Read the current account | Email |
| GET `/api/wallet` | Read the current wallet | Owner, currency, balance and status |
| GET `/api/wallet/transactions` | Read wallet history | Direction, status, search and page metadata |
| POST `/api/transfers` | Move a specified amount locally | Reference, balances and ledger postings |
| GET `/api/transfers` | Read transfer history | Status and matching references |
| GET `/api/transfers/{id}` | Read one transfer | Matching ID and reference |
| GET `/api/ledger/entries` | Read wallet postings | Debit or credit, amount and reference |
| GET `/api/ledger/entries/{id}` | Read one posting | Same fields as the list item |
| GET `/api/ledger/summary` | Read totals | Debit and credit sums and entry count |

## Study one example

In the local H2 run, Aarav sent INR 1 to Priya. Aarav's balance changed from 67,800 to 67,799 and Priya's changed from 48,700 to 48,701. Separate ledger requests showed one debit and one credit of INR 1. The creation response had an empty ledger list. Repeating the request with the same key returned the same reference and left balances unchanged.

Transfer history and detail returned HTTP 500 in repeated local runs. The local log showed a lazy initialization error. See BUG-001 and BUG-002 in `defects.md` for the observed behavior and reproduction steps. The intended registration opening balance and replay status remain questions.

## Practice in order

1. Read the test plan and identify the scope and environment.
2. Match each API route to its controller and request or response fields.
3. Import the functional Postman collection. Use a disposable local instance. Set private variables locally and leave write requests disabled until using disposable data.
4. Compare a case's expected result with the execution report. Explain what evidence supports its verdict.
5. Read the schema migrations. Trace a transfer from its sender and recipient wallets to its ledger entries.
6. Read the defect report and practise explaining the reproduction steps and impact.
7. Review the regression suite and explain which cases to repeat after a change.

## Interview practice

Explain how you would calculate expected balances, compare debit and credit amounts, check a repeated request, and record a failure with reproducible steps. Mention that the recorded run used H2 and HTTP requests from a Python script. PostgreSQL and the hosted deployment were not tested in that run. Some cases passed only for the sampled behavior described in the report.

## Prompt for a tutor

Use this repository's `QA-Documentation` folder to teach me LedgerPay manual QA one topic at a time. Start with the architecture and API inventory. Ask me to explain a wallet transfer and its ledger entries, then review my answer. Use the execution report for actual results and identify untested cases. Give me a short practice question after each topic. Do not invent results.
