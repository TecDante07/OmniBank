-- Tarea 17: comparación ROWS/RANGE sobre eventos reales.
SELECT t.transaction_id,t.account_id,t.tx_timestamp,t.amount,
       SUM(t.amount) OVER(PARTITION BY t.account_id ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS acumulado_rows,
       SUM(t.amount) OVER(PARTITION BY t.account_id ORDER BY t.tx_timestamp
         RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS acumulado_range
FROM core.transactions t ORDER BY t.account_id,t.tx_timestamp,t.transaction_id;

-- Diagnóstico aislado: dos importes comparten la misma marca temporal.
WITH muestra(id,fecha,importe) AS (
 VALUES (1,TIMESTAMP '2026-01-01 10:00',10),
        (2,TIMESTAMP '2026-01-01 10:00',20),
        (3,TIMESTAMP '2026-01-02 10:00',30)
)
SELECT id,fecha,importe,
       SUM(importe) OVER(ORDER BY fecha,id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_acumulado,
       SUM(importe) OVER(ORDER BY fecha RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS range_acumulado
FROM muestra ORDER BY fecha,id;
-- La muestra produce ROWS 10,30,60 y RANGE 30,30,60; no inserta filas en core.