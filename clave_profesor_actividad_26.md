Clave Act. 26 — GIN, BRIN, GiST y refresco materializado
Day 26 Answer
Key — GIN, BRIN,
GiST y refresco
materializado
Expected Result
El evento BALANCE_UPDATED se localiza por el contrato real del ledger. La
consulta temporal y la textual encuentran datos de la semilla; el refresco conserva
los totales esperados.


Reference Solution
    CREATE INDEX IF NOT EXISTS idx_cdc_payload_gin

ON audit.universal_cdc_ledger USING gin(payload);
CREATE INDEX IF NOT EXISTS idx_cdc_recorded_brin
ON audit.universal_cdc_ledger USING brin(recorded_at);
CREATE INDEX IF NOT EXISTS idx_tx_description_fts
ON core.transactions USING
gin(to_tsvector('spanish',coalesce(description,'')));
CREATE TABLE IF NOT EXISTS audit.review_windows (
 window_id bigserial PRIMARY KEY, review_period tstzrange NOT NULL
);
INSERT INTO audit.review_windows(review_period)
SELECT tstzrange('2026-09-01 00:00+00','2026-10-01 00:00+00','[)')
WHERE NOT EXISTS (SELECT 1 FROM audit.review_windows);
CREATE INDEX IF NOT EXISTS idx_review_windows_gist
ON audit.review_windows USING gist(review_period);
SELECT event_id FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance';
SELECT event_id,recorded_at FROM audit.universal_cdc_ledger
WHERE recorded_at>=TIMESTAMPTZ '2000-01-01 00:00+00';
SELECT window_id FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';
SELECT transaction_id FROM core.transactions
WHERE to_tsvector('spanish',coalesce(description,'')) @@
plainto_tsquery('spanish','Abono');
EXPLAIN SELECT event_id FROM audit.universal_cdc_ledger
WHERE payload ? 'new_balance';
EXPLAIN SELECT event_id FROM audit.universal_cdc_ledger
WHERE recorded_at>=TIMESTAMPTZ '2000-01-01 00:00+00';
EXPLAIN SELECT transaction_id FROM core.transactions
WHERE to_tsvector('spanish',coalesce(description,'')) @@
plainto_tsquery('spanish','Abono');
EXPLAIN SELECT window_id FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';
REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT (SELECT COUNT(*) FROM core.transactions) AS source_count,
       (SELECT COALESCE(SUM(tx_count),0) FROM
analytics.mv_monthly_account_volume) AS materialized_count,
       (SELECT COALESCE(SUM(amount),0) FROM core.transactions) AS
source_gross_volume,
       (SELECT COALESCE(SUM(gross_volume),0) FROM
analytics.mv_monthly_account_volume) AS materialized_gross_volume;
Lectura de la solución: GIN atiende los operadores JSONB y la búsqueda textual;
BRIN resume el orden temporal de recorded_at; GiST indexa el rango de la tabla
auxiliar de períodos de revisión. Con esta semilla pequeña, un plan secuencial sigue
siendo válido y la interpretación debe partir de las filas devueltas.


Common Valid Variations
Se acepta otra clase de operadores compatible si la consulta de JSONB, tiempo o
texto devuelve los mismos registros y el índice se justifica por el operador real.


Common Mistakes
Un índice sobre una expresión distinta de la usada por el predicado no demuestra la
técnica; leer un campo inexistente del ledger rompe la secuencia de artefactos.


Grading Rubric
   ● 35%: Confirma que el ledger creado el día 24 contiene event_type, payload y
     recorded_at; inspecciona el evento de balance antes de indexarlo.
   ● 30%: Crea los índices GIN y BRIN sobre columnas reales; declara y puebla
     audit.review_windows antes de usar su índice GiST de rangos.
   ● 20%: Comprueba el resultado con datos reproducibles: El evento
     BALANCE_UPDATED se localiza por el contrato real del ledger. La consulta
     temporal y la textual encuentran datos de la semilla; el refresco conserva los
     totales esperados.
   ● 15%: Reconoce y evita este error: Un índice sobre una expresión distinta de
     la usada por el predicado no demuestra la técnica; leer un campo inexistente
     del ledger rompe la secuencia de artefactos.
