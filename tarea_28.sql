-- Tarea 28: resumen materializado de flujo por cliente.
CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_customer_flow AS
WITH account_counts AS (
 SELECT customer_id,COUNT(*) AS account_count FROM core.accounts GROUP BY customer_id
), event_flow AS (
 SELECT a.customer_id,COUNT(t.transaction_id) AS event_count,
        COALESCE(SUM(t.amount),0) AS gross_volume,
        COALESCE(SUM(core.fn_signed_amount(t.tx_type,t.amount)),0) AS net_recorded_flow
 FROM core.accounts a LEFT JOIN core.transactions t USING(account_id)
 GROUP BY a.customer_id
)
SELECT c.customer_id,c.first_name,c.last_name,
       COALESCE(ac.account_count,0) AS account_count,
       COALESCE(ef.event_count,0) AS event_count,
       COALESCE(ef.gross_volume,0) AS gross_volume,
       COALESCE(ef.net_recorded_flow,0) AS net_recorded_flow
FROM core.customers c LEFT JOIN account_counts ac USING(customer_id)
LEFT JOIN event_flow ef USING(customer_id);

CREATE UNIQUE INDEX IF NOT EXISTS ux_mv_customer_flow_customer
ON analytics.mv_customer_flow(customer_id);

SELECT * FROM analytics.mv_customer_flow ORDER BY last_name,first_name;
SELECT COUNT(*) AS clientes,SUM(account_count) AS cuentas,SUM(event_count) AS eventos,
       SUM(gross_volume) AS volumen_bruto,SUM(net_recorded_flow) AS flujo_neto
FROM analytics.mv_customer_flow;

SELECT COUNT(*) AS clientes_fuente FROM core.customers;
SELECT COUNT(*) AS cuentas_fuente FROM core.accounts;
SELECT COUNT(*) AS eventos_fuente,COALESCE(SUM(amount),0) AS volumen_fuente
FROM core.transactions;
-- Refrescar tras nuevas cargas: REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_customer_flow;
-- TRANSFER se interpreta como salida de la cuenta asociada; no se identifica receptor.
-- El flujo parcial no reconstruye accounts.balance, que permanece como dato almacenado.