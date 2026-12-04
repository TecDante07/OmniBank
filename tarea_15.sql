-- Tarea 15: medias por cuenta y moneda sin alterar el grano de movimiento.
SELECT t.transaction_id,t.account_id,a.currency,t.amount,t.tx_timestamp,
       AVG(t.amount) OVER (PARTITION BY t.account_id) AS promedio_cuenta,
       AVG(t.amount) OVER (PARTITION BY a.currency) AS promedio_moneda,
       SUM(t.amount) OVER (PARTITION BY t.account_id
         ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS volumen_acumulado
FROM core.transactions t JOIN core.accounts a USING(account_id)
ORDER BY t.account_id,t.tx_timestamp,t.transaction_id;

-- Verificaciones independientes: promedio de ACCT-1001 y de todos los eventos USD.
SELECT a.account_number,AVG(t.amount) AS promedio_cuenta,COUNT(*) AS eventos
FROM core.accounts a JOIN core.transactions t USING(account_id)
WHERE a.account_number='ACCT-1001' GROUP BY a.account_number;
SELECT a.currency,AVG(t.amount) AS promedio_moneda,COUNT(*) AS eventos
FROM core.accounts a JOIN core.transactions t USING(account_id)
WHERE a.currency='USD' GROUP BY a.currency;
-- La ventana no reemplaza accounts.balance: mide importes de eventos registrados.