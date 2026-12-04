-- Tarea 16: comparación de meses observados por cuenta.
WITH mensual AS (
 SELECT account_id,date_trunc('month',tx_timestamp)::date AS mes,
        COUNT(*) AS eventos,SUM(amount) AS volumen_mensual
 FROM core.transactions GROUP BY account_id,date_trunc('month',tx_timestamp)::date
), comparacion AS (
 SELECT *,LAG(mes) OVER(PARTITION BY account_id ORDER BY mes) AS mes_anterior,
        LAG(volumen_mensual) OVER(PARTITION BY account_id ORDER BY mes) AS volumen_mes_anterior
 FROM mensual
)
SELECT a.account_number,c.mes,c.eventos,c.volumen_mensual,c.mes_anterior,c.volumen_mes_anterior,
       c.volumen_mensual-c.volumen_mes_anterior AS diferencia_vs_mes_observado
FROM comparacion c JOIN core.accounts a USING(account_id)
ORDER BY a.account_number,c.mes;

SELECT date_trunc('month',tx_timestamp)::date AS mes,COUNT(*) AS eventos,
       COUNT(DISTINCT account_id) AS cuentas_con_eventos,SUM(amount) AS volumen
FROM core.transactions GROUP BY date_trunc('month',tx_timestamp)::date ORDER BY mes;
SELECT COUNT(*) AS grupos_cuenta_mes
FROM (SELECT account_id,date_trunc('month',tx_timestamp) AS mes
      FROM core.transactions GROUP BY account_id,date_trunc('month',tx_timestamp)) g;
-- LAG compara meses existentes; no crea meses calendario vacíos ni convierte NULL en cero.