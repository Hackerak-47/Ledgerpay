# Application and feature checklist

LedgerPay has a React 18 and TypeScript frontend built with Vite. The Java Spring Boot 3.3.5 backend uses Spring Data JPA, PostgreSQL and Flyway. A separate local profile uses in-memory H2. Java 17 is the configured build target. The frontend calls the REST API using Axios.

| ID | Feature | Source location | Functional checks |
|---|---|---|---|
| F01 | Login and registration | AuthController, AuthService | Valid input, required fields, duplicate email, new wallet |
| F02 | Current user | AuthController | Account details returned |
| F03 | Wallet and balance | WalletController, WalletService | Owner, currency, balance, status |
| F04 | Transaction history | WalletService | Pagination, direction, status, search |
| F05 | Transfer creation | TransferService | Amount, recipient, balance changes, ledger entries |
| F06 | Transfer history and detail | TransferController | Pagination and matching reference |
| F07 | Ledger | LedgerService | Entry details, totals, count |
| F08 | Fraud flags | FraudDetectionService | Flagged transfer status and recorded reason |
| F09 | Health | Actuator configuration | Service health response |

## Data and deployment

`users` has one `wallets` row per user. `transfers` links sender and recipient wallets. `ledger_entries` links a transfer and wallet; `fraud_flags` links a transfer. Monetary values use `NUMERIC(19,4)` in PostgreSQL and `BigDecimal` in Java.

Flyway migrations V1–V6 define schema and demo data. `backend/Dockerfile` builds a Java 17 container. `docker-compose.yml` starts PostgreSQL 16 for local use. `frontend/vercel.json` contains a single-page application rewrite. A Render deployment URL was supplied by the owner; its deployed version and configuration were not verified.

Existing backend tests cover controller, service, repository and seed behavior under `backend/src/test`. Frontend pages cover login, dashboard, wallet, transfers and ledger. This checklist reflects source inspection; execution status is tracked separately.
