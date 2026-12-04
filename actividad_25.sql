-- Actividad 25: consultas estables y planes antes/después de índices.
SELECT t.transaction_id,t.tx_timestamp,t.amount,t.tx_type
FROM core.transactions t
WHERE t.account_id=(SELECT account_id FROM core.accounts WHERE account_number='ACCT-1001')
  AND t.tx_timestamp>='2026-09-01 00:00:00+00'
ORDER BY t.tx_timestamp DESC,t.transaction_id;
EXPLAIN (ANALYZE,BUFFERS)
SELECT t.transaction_id,t.tx_timestamp,t.amount,t.tx_type
FROM core.transactions t
WHERE t.account_id=(SELECT account_id FROM core.accounts WHERE account_number='ACCT-1001')
  AND t.tx_timestamp>='2026-09-01 00:00:00+00'
ORDER BY t.tx_timestamp DESC,t.transaction_id;

SELECT account_number,customer_id,is_active FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111'::uuid AND is_active;
EXPLAIN (ANALYZE,BUFFERS)
SELECT account_number,customer_id,is_active FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111'::uuid AND is_active;

CREATE INDEX IF NOT EXISTS ix_transactions_account_timestamp
ON core.transactions(account_id,tx_timestamp DESC) INCLUDE(amount,tx_type);
CREATE INDEX IF NOT EXISTS ix_accounts_active_customer
ON core.accounts(customer_id) WHERE is_active;

EXPLAIN (ANALYZE,BUFFERS)
SELECT t.transaction_id,t.tx_timestamp,t.amount,t.tx_type
FROM core.transactions t
WHERE t.account_id=(SELECT account_id FROM core.accounts WHERE account_number='ACCT-1001')
  AND t.tx_timestamp>='2026-09-01 00:00:00+00'
ORDER BY t.tx_timestamp DESC,t.transaction_id;
EXPLAIN (ANALYZE,BUFFERS)
SELECT account_number,customer_id,is_active FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111'::uuid AND is_active;
-- Registrar versión, nodos y filas observados; no inventar tiempos ni exigir Index Scan.