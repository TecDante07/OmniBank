Clave Act. Día 25 — Planes de ejecución e índices B-tree
Day 25 Answer
Key — Planes de
ejecución e índices
B-tree
Expected Result
Ambas consultas devuelven filas de la semilla. El informe describe el plan realmente
observado, ya sea secuencial o indexado.


Reference Solution
   SELECT transaction_id,amount,tx_type,tx_timestamp FROM core.transactions

WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id,amount,tx_type,tx_timestamp FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
CREATE INDEX IF NOT EXISTS idx_tx_account_time
ON core.transactions(account_id,tx_timestamp DESC) INCLUDE (amount,tx_type);
CREATE INDEX IF NOT EXISTS idx_accounts_active_customer
ON core.accounts(customer_id) WHERE is_active;
ANALYZE core.transactions;
ANALYZE core.accounts;
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id,amount,tx_type,tx_timestamp FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
Lectura de la solución: El equipo de rendimiento prepara consultas habituales por
cuenta, fecha y tipo de movimiento. Con pocas filas, PostgreSQL puede preferir un
escaneo secuencial aunque exista un índice correcto. La actividad documenta la
consulta y su plan observado antes y después del DDL; no promete una mejora de
tiempo o tamaño sin una carga reproducible.


Common Valid Variations
Se aceptan índices con orden alternativo de columnas si el estudiante justifica la
consulta concreta que aprovecha ese prefijo y verifica resultados iguales.


Common Mistakes
Un índice parcial con predicado distinto al filtro de consulta puede no utilizarse;
confundir el plan esperado con el observado invalida la conclusión de rendimiento.


Grading Rubric
   ● 35%: Escribe dos consultas reales sobre OmniBank: una búsqueda por
     account_id y tx_timestamp y otra sobre un subconjunto activo o de tipo
     específico. Comprueba primero sus filas de resultado.
   ● 30%: Registra EXPLAIN (ANALYZE, BUFFERS) para cada consulta antes de
     crear índices. Conserva el texto del plan como observación del entorno, no
     como resultado universal.
   ● 20%: Comprueba el resultado con datos reproducibles: Ambas consultas
     devuelven filas de la semilla. El informe describe el plan realmente
     observado, ya sea secuencial o indexado.
   ● 15%: Reconoce y evita este error: Un índice parcial con predicado distinto al
     filtro de consulta puede no utilizarse; confundir el plan esperado con el
     observado invalida la conclusión de rendimiento.
