# Functional API inventory

Routes come from the controller mappings. Base URL for disposable testing is `http://localhost:18081` when started on that port. Response fields below describe source structures.

| Method | Path | Input | Response |
|---|---|---|---|
| GET | `/actuator/health` | None | Health status |
| POST | `/api/auth/login` | email, password | token, tokenType, expiresIn, email, name, walletId |
| POST | `/api/auth/register` | name, email, password | Account and token fields |
| GET | `/api/auth/me` | None | email, authorities |
| GET | `/api/wallet` | None | id, currency, balance, status, ownerName, ownerEmail |
| GET | `/api/wallet/transactions` | page, size, search, direction, status | Page of transaction summaries |
| POST | `/api/transfers` | recipientEmail, amount, optional description, optional Idempotency-Key | Transfer and ledger entries |
| GET | `/api/transfers` | page, size | Page of transfers |
| GET | `/api/transfers/{id}` | Numeric ID | Transfer detail |
| GET | `/api/ledger/entries` | page, size, optional transferId | Page of ledger entries |
| GET | `/api/ledger/entries/{id}` | Numeric ID | Ledger entry |
| GET | `/api/ledger/summary` | None | totalDebits, totalCredits, entryCount, currency |

Paged responses contain `content`, `page`, `size`, `totalElements`, `totalPages`, `first` and `last`. Default page is 0 and size is 20. Transfer amounts require at least 0.01 and at most four decimal places. Registration names have length 2–100 and passwords length 6–64. Error responses use status, error, message, path, timestamp and optional fieldErrors.
