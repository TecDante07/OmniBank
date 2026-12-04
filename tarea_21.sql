-- Tarea 21: refresco concurrente y reconciliación mensual.
SELECT schemaname,matviewname,is_populated FROM pg_matviews
WHERE schemaname='analytics' AND matviewname='mv_monthly_account_volume';
SELECT indexname,indexdef FROM pg_indexes
WHERE schemaname='analytics' AND tablename='mv_monthly_account_volume';
REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;

SELECT month,SUM(tx_count) AS eventos,SUM(gross_volume) AS volumen
FROM analytics.mv_monthly_account_volume GROUP BY month ORDER BY month;
SELECT date_trunc('month',tx_timestamp)::date AS month,COUNT(*) AS eventos,SUM(amount) AS volumen
FROM core.transactions GROUP BY date_trunc('month',tx_timestamp)::date ORDER BY month;
SELECT COUNT(*) AS cuentas_en_vista FROM analytics.vw_customer_activity;
-- Contrastar septiembre (4 eventos/800) y octubre (2 eventos/200); clave única (account_id,month).