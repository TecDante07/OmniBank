Clave Tar. 25 — Extensión de Planes de ejecución e
índices B-tree



Day 25 Answer
Key — Extensión
de Planes de
ejecución e índices
B-tree
Expected Result
La consulta de retiros encuentra importes 50 y 75; la cuenta activa ACCT-1001
aparece. No se exige un tipo de plan fijo.


Reference Solution
   CREATE INDEX IF NOT EXISTS idx_tx_withdrawal_50

ON core.transactions(account_id,tx_timestamp DESC)
WHERE tx_type='WITHDRAWAL' AND amount>=50;
CREATE INDEX IF NOT EXISTS idx_accounts_active_customer
ON core.accounts(customer_id) WHERE is_active;
SELECT transaction_id,amount FROM core.transactions
WHERE tx_type='WITHDRAWAL' AND amount>=50
  AND account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id,amount FROM core.transactions
WHERE tx_type='WITHDRAWAL' AND amount>=50
  AND account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
Lectura de la solución: La investigación se centra ahora en retiros y cuentas
activas. El primer índice parcial solo contiene el tipo WITHDRAWAL; el segundo
ayuda a una consulta operativa sobre cuentas vigentes. La tarea prolonga el método
de medición de la actividad con una justificación de predicado y costo de
mantenimiento.


Common Valid Variations
Se aceptan índices con orden alternativo de columnas si el estudiante justifica la
consulta concreta que aprovecha ese prefijo y verifica resultados iguales.


Common Mistakes
Un índice parcial con predicado distinto al filtro de consulta puede no utilizarse;
confundir el plan esperado con el observado invalida la conclusión de rendimiento.


Grading Rubric
   ● 35%: Define o inspecciona el índice parcial para tx_type WITHDRAWAL y
     consulta los retiros reales de John, incluido el evento de octubre.
   ● 30%: Define o inspecciona un índice parcial sobre cuentas activas y ejecuta
     una búsqueda concreta de ACCT-1001. Compara resultados con la tabla
     antes de analizar el plan.
   ● 20%: Comprueba el resultado con datos reproducibles: La consulta de retiros
     encuentra importes 50 y 75; la cuenta activa ACCT-1001 aparece. No se
     exige un tipo de plan fijo.
   ● 15%: Reconoce y evita este error: Un índice parcial con predicado distinto al
     filtro de consulta puede no utilizarse; confundir el plan esperado con el
     observado invalida la conclusión de rendimiento.
