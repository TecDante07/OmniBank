-- Actividad 15: ventanas de comparación y volumen acumulado
SELECT t.transaction_id,t.account_id,t.amount,t.tx_timestamp,
       AVG(t.amount) OVER (PARTITION BY t.account_id) AS promedio_cuenta,
       SUM(t.amount) OVER (
         PARTITION BY t.account_id
         ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS volumen_bruto_acumulado
FROM core.transactions t
ORDER BY t.account_id,t.tx_timestamp,t.transaction_id;

-- Control independiente por cuenta; no sustituye el detalle por movimiento.
SELECT account_id,COUNT(*) AS eventos,AVG(amount) AS promedio,SUM(amount) AS volumen_bruto
FROM core.transactions GROUP BY account_id ORDER BY account_id;

-- Control de ACCT-1001 y del total de eventos.
SELECT a.account_number,t.transaction_id,t.amount,t.tx_timestamp,
       AVG(t.amount) OVER (PARTITION BY t.account_id) AS promedio_cuenta,
       SUM(t.amount) OVER (PARTITION BY t.account_id ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS volumen_acumulado
FROM core.transactions t JOIN core.accounts a USING(account_id)
WHERE a.account_number='ACCT-1001'
ORDER BY t.tx_timestamp,t.transaction_id;
SELECT COUNT(*) AS total_eventos FROM core.transactions;