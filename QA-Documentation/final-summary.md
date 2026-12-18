# QA summary

The latest local H2 run produced 21 passing result rows and one failure across 21 planned cases. FCT-13 has an extra boundary result row. Transfer history and detail returned HTTP 500 in repeated runs. The creation response also omitted ledger entries despite matching postings being visible through the ledger endpoint. See [defects](defects.md) and the [execution report](execution-report.md).

Wallet arithmetic, duplicate prevention, input boundaries, failed transfer behavior and a bounded pair of concurrent local transfers were checked. An earlier concurrency assertion failed without sufficient balance evidence, so that result remains inconclusive. PostgreSQL and Render were not tested. The local result does not establish production readiness.

Resolve the reported defects, retest affected cases and run the read-only PostgreSQL checks in a dedicated QA database before making a release recommendation. The intended signup balance and replay status still need confirmation.

For interview practice, explain the before and after balances, matched ledger postings, retry reference and the observed transfer-detail failure. Describe which checks used H2 and which remain pending.
