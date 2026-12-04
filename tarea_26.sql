-- Tarea 26: lectura del evento CDC y reconciliación de la materializada.
SELECT event_id,source_table,event_type,record_id,
       payload->>'old_balance' AS old_balance,payload->>'new_balance' AS new_balance,recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance' ORDER BY event_id;
EXPLAIN (ANALYZE,BUFFERS)
SELECT event_id,record_id,payload->>'new_balance'
FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance';

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT SUM(tx_count) AS eventos_materializados,SUM(gross_volume) AS volumen_materializado
FROM analytics.mv_monthly_account_volume;
SELECT COUNT(*) AS eventos_fuente,COALESCE(SUM(amount),0) AS volumen_fuente
FROM core.transactions;
-- Operadores: ?/GIN JSONB; recorded_at/BRIN; @>/GiST de rangos.