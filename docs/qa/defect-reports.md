# LedgerPay Defect Reports

No confirmed runtime defects have been reported so far.

## Requirement question RQ-001 — Registration opening balance

- **Observation:** README states that customer registration creates a zero-balance wallet. Current `AuthService.register` source sets a new wallet to ₹500.
- **Classification:** Requirement clarification, not a confirmed defect.
- **Evidence needed:** Confirm expected product requirement, then observe a newly registered user in the active local environment and inspect wallet balance.
- **Disposition:** Open; do not report as a product bug until expected behavior is agreed and runtime behavior is captured.

## Requirement question RQ-002 — Idempotent replay HTTP status

- **Observation:** README's transfer sequence says an idempotency replay returns HTTP `200 OK`. `TransferController.createTransfer` sets HTTP `201 Created` for every successful `createTransfer` service result, including a replay result.
- **Classification:** Documentation/requirement mismatch from static inspection; runtime response not yet observed.
- **Observed:** The local H2 run returned 201 for both calls, with the same reference and unchanged balances on retry.
- **Evidence needed:** Confirm the intended status with the product owner.
- **Disposition:** Open; record observed behavior and clarify intended contract before calling this a defect.
