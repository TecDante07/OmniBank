-- Actividad 17: marco móvil de dos eventos y promedio excluyendo la fila actual.
SELECT t.transaction_id,t.account_id,t.amount,t.tx_timestamp,
       SUM(t.amount) OVER(PARTITION BY t.account_id ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN 1 PRECEDING AND CURRENT ROW) AS suma_dos_ultimos_eventos,
       AVG(t.amount) OVER(PARTITION BY t.account_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING EXCLUDE CURRENT ROW) AS promedio_otras_observaciones
FROM core.transactions t ORDER BY t.account_id,t.tx_timestamp,t.transaction_id;

SELECT a.account_number,t.amount,t.tx_timestamp,
       SUM(t.amount) OVER(PARTITION BY t.account_id ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN 1 PRECEDING AND CURRENT ROW) AS suma_dos_eventos,
       AVG(t.amount) OVER(PARTITION BY t.account_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING EXCLUDE CURRENT ROW) AS promedio_sin_fila_actual
FROM core.transactions t JOIN core.accounts a USING(account_id)
WHERE a.account_number='ACCT-1001' ORDER BY t.tx_timestamp,t.transaction_id;