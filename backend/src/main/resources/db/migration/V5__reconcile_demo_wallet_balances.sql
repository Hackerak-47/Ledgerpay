-- Apply the seeded transfers to the opening balances so wallet aggregates match
-- the append-only double-entry history for every demo account.
UPDATE wallets SET balance = balance - 7200.0000 WHERE id = 1;
UPDATE wallets SET balance = balance + 3700.0000 WHERE id = 2;
UPDATE wallets SET balance = balance + 6700.0000 WHERE id = 3;
UPDATE wallets SET balance = balance + 2800.0000 WHERE id = 4;
UPDATE wallets SET balance = balance - 6000.0000 WHERE id = 5;
