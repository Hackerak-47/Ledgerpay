-- Read-only PostgreSQL checks. Run against a dedicated local QA database.
-- Opening balances include external demo funding. A wallet balance cannot be
-- reconstructed from transfer entries alone without its opening balance.
BEGIN TRANSACTION READ ONLY;

-- Wallet ownership and current balance, without password hashes.
SELECT u.email, w.id AS wallet_id, w.currency, w.balance, w.status
FROM users u JOIN wallets w ON w.user_id = u.id
ORDER BY w.id;

-- Transfer parties and status. Replace the limit as needed.
SELECT t.id, t.reference, s.email AS sender, r.email AS recipient,
       t.amount, t.currency, t.status
FROM transfers t
JOIN wallets sw ON sw.id = t.sender_wallet_id
JOIN users s ON s.id = sw.user_id
JOIN wallets rw ON rw.id = t.recipient_wallet_id
JOIN users r ON r.id = rw.user_id
ORDER BY t.id DESC LIMIT 50;

-- Posted transfers should have one matching debit and one matching credit.
-- An empty result means no discrepancies in the rows checked.
SELECT t.id, t.reference, t.amount,
       COUNT(e.id) FILTER (WHERE e.entry_type = 'DEBIT' AND e.wallet_id = t.sender_wallet_id AND e.amount = t.amount) AS matching_debits,
       COUNT(e.id) FILTER (WHERE e.entry_type = 'CREDIT' AND e.wallet_id = t.recipient_wallet_id AND e.amount = t.amount) AS matching_credits,
       COUNT(e.id) AS entry_count
FROM transfers t LEFT JOIN ledger_entries e ON e.transfer_id = t.id
WHERE t.status IN ('COMPLETED', 'FLAGGED')
GROUP BY t.id, t.reference, t.amount
HAVING COUNT(e.id) != 2
    OR COUNT(e.id) FILTER (WHERE e.entry_type = 'DEBIT' AND e.wallet_id = t.sender_wallet_id AND e.amount = t.amount) != 1
    OR COUNT(e.id) FILTER (WHERE e.entry_type = 'CREDIT' AND e.wallet_id = t.recipient_wallet_id AND e.amount = t.amount) != 1;

-- Failed transfers should have no ledger postings.
SELECT t.id, t.reference, COUNT(e.id) AS entry_count
FROM transfers t JOIN ledger_entries e ON e.transfer_id = t.id
WHERE t.status = 'FAILED'
GROUP BY t.id, t.reference;

-- Net posted movement per wallet. Compare to a recorded opening balance.
SELECT w.id, w.balance,
       COALESCE(SUM(CASE WHEN e.entry_type = 'CREDIT' THEN e.amount
                         WHEN e.entry_type = 'DEBIT' THEN -e.amount ELSE 0 END), 0) AS net_movement
FROM wallets w LEFT JOIN ledger_entries e ON e.wallet_id = w.id
GROUP BY w.id, w.balance ORDER BY w.id;

ROLLBACK;
