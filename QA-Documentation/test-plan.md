# Functional test plan

| Item | Plan |
|---|---|
| Objective | Verify wallet balances, transfer outcomes, history and ledger consistency |
| Scope | Functional API behavior and supporting database observations |
| Environment | Disposable local H2 profile first. PostgreSQL checks require a dedicated local database |
| Production | Render is treated as production. No write, replay or concurrent requests without explicit authorization |
| Tools | Postman, read-only PostgreSQL queries, local PowerShell runner |
| Entry criteria | Local service healthy, known demo accounts, baseline balances recorded |
| Exit criteria | Record actual results and evidence for executed cases, list unrun cases and open questions |
| Risks | Shared data may change balances. H2 behavior may differ from PostgreSQL. Deployment version may differ from source |

Use a unique key for each new transfer and the same key for a retry. Capture balances before and after. Record only observed outcomes. Keep tokens and passwords out of evidence.
