-- Tarea 25: índice parcial de retiros e índice de cuentas activas.
CREATE INDEX IF NOT EXISTS idx_tx_withdrawal_50
ON core.transactions(account_id,tx_timestamp DESC)
WHERE tx_type='WITHDRAWAL' AND amount>=50;

CREATE INDEX IF NOT EXISTS idx_accounts_active_customer
ON core.accounts(customer_id) WHERE is_active;

-- Los retiros de John incluyen los importes 50 y 75.
SELECT transaction_id,amount
FROM core.transactions
WHERE tx_type='WITHDRAWAL' AND amount>=50
  AND account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
EXPLAIN (ANALYZE,BUFFERS)
SELECT transaction_id,amount
FROM core.transactions
WHERE tx_type='WITHDRAWAL' AND amount>=50
  AND account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

-- Consulta concreta sobre cuentas activas de John.
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
EXPLAIN (ANALYZE,BUFFERS)
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
-- No se exige un tipo de plan fijo: un Seq Scan puede ser óptimo en una semilla pequeña.