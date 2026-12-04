Clave Tar. 26 — Extensión de GIN, BRIN, GiST y refresco
materializado



Day 26 Answer
Key — Extensión
de GIN, BRIN,
GiST y refresco
materializado
Expected Result
El ledger contiene un evento con payload.new_balance; la materializada representa
seis movimientos, igual que la fuente.
Reference Solution
   ANALYZE audit.universal_cdc_ledger;

ANALYZE core.transactions;
SELECT event_id,record_id,recorded_at,payload->>'new_balance' AS new_balance
FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance';
EXPLAIN (ANALYZE, BUFFERS)
SELECT event_id FROM audit.universal_cdc_ledger WHERE payload ? 'new_balance';
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id FROM core.transactions
WHERE to_tsvector('spanish',coalesce(description,'')) @@
plainto_tsquery('spanish','Abono');
REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT (SELECT COUNT(*) FROM core.transactions) AS base_count,
       (SELECT COALESCE(SUM(tx_count),0) FROM
analytics.mv_monthly_account_volume) AS materialized_count,
       (SELECT COALESCE(SUM(amount),0) FROM core.transactions) AS base_volume,
       (SELECT COALESCE(SUM(gross_volume),0) FROM
analytics.mv_monthly_account_volume) AS materialized_volume;
Lectura de la solución: La consulta identifica el evento por event_type, conserva
record_id y recorded_at y extrae el nuevo balance de payload. GIN corresponde a
payload ? y a la búsqueda textual, BRIN al rango sobre recorded_at y GiST a
review_period @> de la actividad. Tras el refresco, conteo y volumen coinciden con
la fuente; los planes de esta semilla no implican una ganancia general.


Common Valid Variations
Se acepta otra clase de operadores compatible si la consulta de JSONB, tiempo o
texto devuelve los mismos registros y el índice se justifica por el operador real.


Common Mistakes
Un índice sobre una expresión distinta de la usada por el predicado no demuestra la
técnica; leer un campo inexistente del ledger rompe la secuencia de artefactos.


Grading Rubric
   ● 35%: Consulta audit.universal_cdc_ledger por event_type
     BALANCE_UPDATED y extrae de payload el nuevo balance; conserva
     record_id y recorded_at para rastrear el evento.
   ● 30%: Refresca la materializada poblada y suma su número de movimientos y
     volumen; contrasta ambos con core.transactions.
   ● 20%: Comprueba el resultado con datos reproducibles: El ledger contiene un
     evento con payload.new_balance; la materializada representa seis
     movimientos, igual que la fuente.
   ● 15%: Reconoce y evita este error: Un índice sobre una expresión distinta de
     la usada por el predicado no demuestra la técnica; leer un campo inexistente
     del ledger rompe la secuencia de artefactos.
