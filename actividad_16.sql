-- Actividad 16: carga idempotente de octubre.
SELECT COUNT(*) AS eventos_antes FROM core.transactions;

INSERT INTO core.transactions(transaction_id,account_id,amount,tx_type,description,tx_timestamp)
SELECT '10000000-0000-0000-0000-000000000005'::uuid,a.account_id,75,'WITHDRAWAL',
       'Retiro histórico de octubre','2026-10-01 10:00:00+00'::timestamptz
FROM core.accounts a WHERE a.account_number='ACCT-1001'
ON CONFLICT(transaction_id) DO NOTHING;

INSERT INTO core.transactions(transaction_id,account_id,amount,tx_type,description,tx_timestamp)
SELECT '10000000-0000-0000-0000-000000000006'::uuid,a.account_id,125,'DEPOSIT',
       'Depósito histórico de octubre','2026-10-02 10:00:00+00'::timestamptz
FROM core.accounts a WHERE a.account_number='ACCT-2001'
ON CONFLICT(transaction_id) DO NOTHING;

SELECT COUNT(*) AS eventos_despues FROM core.transactions;
-- Ranking por cuenta activa: agregar primero y después aplicar ventanas.
WITH volumen_cuenta AS (
 SELECT a.account_id,a.account_number,a.currency,
        COALESCE(SUM(t.amount),0) AS volumen_bruto
 FROM core.accounts a LEFT JOIN core.transactions t USING(account_id)
 WHERE a.is_active
 GROUP BY a.account_id,a.account_number,a.currency
)
SELECT *,DENSE_RANK() OVER(PARTITION BY currency ORDER BY volumen_bruto DESC) AS ranking,
       NTILE(4) OVER(PARTITION BY currency ORDER BY volumen_bruto DESC,account_number) AS cuartil
FROM volumen_cuenta ORDER BY currency,ranking,account_number;

-- Vecinos cronológicos reales por cuenta.
SELECT a.account_number,t.transaction_id,t.tx_timestamp,t.amount,
       LAG(t.amount) OVER(PARTITION BY t.account_id ORDER BY t.tx_timestamp,t.transaction_id) AS importe_anterior,
       LEAD(t.amount) OVER(PARTITION BY t.account_id ORDER BY t.tx_timestamp,t.transaction_id) AS importe_siguiente
FROM core.transactions t JOIN core.accounts a USING(account_id)
ORDER BY a.account_number,t.tx_timestamp,t.transaction_id;

-- Reintentar los INSERT anteriores y comprobar que el conteo permanece en seis.
INSERT INTO core.transactions(transaction_id,account_id,amount,tx_type,description,tx_timestamp)
SELECT '10000000-0000-0000-0000-000000000005'::uuid,a.account_id,75,'WITHDRAWAL',
       'Retiro histórico de octubre','2026-10-01 10:00:00+00'::timestamptz
FROM core.accounts a WHERE a.account_number='ACCT-1001'
ON CONFLICT(transaction_id) DO NOTHING;
INSERT INTO core.transactions(transaction_id,account_id,amount,tx_type,description,tx_timestamp)
SELECT '10000000-0000-0000-0000-000000000006'::uuid,a.account_id,125,'DEPOSIT',
       'Depósito histórico de octubre','2026-10-02 10:00:00+00'::timestamptz
FROM core.accounts a WHERE a.account_number='ACCT-2001'
ON CONFLICT(transaction_id) DO NOTHING;
SELECT COUNT(*) AS eventos_tras_reintento FROM core.transactions;