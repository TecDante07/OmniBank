-- Actividad 26: GIN, BRIN, GiST y refresco de la vista materializada.
CREATE INDEX IF NOT EXISTS idx_cdc_payload_gin
ON audit.universal_cdc_ledger USING gin(payload);
CREATE INDEX IF NOT EXISTS idx_cdc_recorded_brin
ON audit.universal_cdc_ledger USING brin(recorded_at);
CREATE INDEX IF NOT EXISTS idx_tx_description_fts
ON core.transactions USING gin(to_tsvector('spanish',COALESCE(description,'')));

CREATE TABLE IF NOT EXISTS audit.review_windows (
 window_id bigserial PRIMARY KEY,
 review_period tstzrange NOT NULL
);
INSERT INTO audit.review_windows(review_period)
SELECT tstzrange('2026-09-01 00:00+00','2026-10-01 00:00+00','[)')
WHERE NOT EXISTS(SELECT 1 FROM audit.review_windows);
CREATE INDEX IF NOT EXISTS idx_review_windows_gist
ON audit.review_windows USING gist(review_period);

-- El ledger contiene el evento CDC con la clave new_balance.
SELECT event_id FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance';
EXPLAIN (ANALYZE,BUFFERS)
SELECT event_id FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance';

-- Consulta temporal sobre datos existentes del ledger.
SELECT event_id,recorded_at FROM audit.universal_cdc_ledger
WHERE recorded_at>=TIMESTAMPTZ '2000-01-01 00:00+00';
EXPLAIN (ANALYZE,BUFFERS)
SELECT event_id FROM audit.universal_cdc_ledger
WHERE recorded_at>=TIMESTAMPTZ '2000-01-01 00:00+00';

-- Búsqueda de texto de la semilla.
SELECT transaction_id FROM core.transactions
WHERE to_tsvector('spanish',COALESCE(description,'')) @@ plainto_tsquery('spanish','Abono');
EXPLAIN (ANALYZE,BUFFERS)
SELECT transaction_id FROM core.transactions
WHERE to_tsvector('spanish',COALESCE(description,'')) @@ plainto_tsquery('spanish','Abono');

SELECT window_id FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';
EXPLAIN (ANALYZE,BUFFERS)
SELECT window_id FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT (SELECT COUNT(*) FROM core.transactions) AS source_count,
       (SELECT COALESCE(SUM(tx_count),0) FROM analytics.mv_monthly_account_volume) AS materialized_count,
       (SELECT COALESCE(SUM(amount),0) FROM core.transactions) AS source_gross_volume,
       (SELECT COALESCE(SUM(gross_volume),0) FROM analytics.mv_monthly_account_volume) AS materialized_gross_volume;