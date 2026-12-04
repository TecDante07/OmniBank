Clave Tar. Día 21 — Extensión de Vistas y materialización
de movimientos



Day 21 Answer
Key — Extensión
de Vistas y
materialización de
movimientos
Expected Result
Tras el refresco hay cinco grupos cuenta-mes: cuatro movimientos de septiembre
suman 800 y dos de octubre suman 200.


Reference Solution
   SELECT indexname FROM pg_indexes

WHERE schemaname='analytics' AND tablename='mv_monthly_account_volume'
  AND indexname='uq_mv_monthly_account_volume';
REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT month,COUNT(*) AS account_month_groups,
       SUM(tx_count) AS transaction_count,SUM(gross_volume) AS gross_volume
FROM analytics.mv_monthly_account_volume
GROUP BY month ORDER BY month;
SELECT date_trunc('month',tx_timestamp)::date AS month,
       COUNT(*) AS transaction_count,SUM(amount) AS gross_volume
FROM core.transactions GROUP BY 1 ORDER BY 1;
SELECT COUNT(*) AS account_count FROM analytics.vw_customer_activity;
Lectura de la solución: Los eventos de octubre ya estaban presentes cuando se
creó la materializada. El refresco confirma los mismos totales que la fuente; tras una
carga futura, la vista normal leería el cambio inmediatamente y la materializada
requeriría otro refresco.


Common Valid Variations
Se acepta otra clave única que identifique de forma estable cada grupo cuenta-mes;
la comprobación debe mostrar los mismos cinco grupos y totales.


Common Mistakes
El refresco concurrente necesita vista poblada e índice único que cubra todas las
filas; la consulta de control debe comparar grupos materializados con eventos fuente
sin mezclarlos.


Grading Rubric
   ● 35%: Comprueba que la materializada está poblada, verifica su índice único y
     ejecuta el refresco concurrente.
   ● 30%: Cuenta los grupos por mes y suma el volumen de cada mes en la vista
     materializada. Contrasta los totales con una agregación directa de
     core.transactions.
   ● 20%: Comprueba el resultado con datos reproducibles: Tras el refresco hay
     cinco grupos cuenta-mes: cuatro movimientos de septiembre suman 800 y
     dos de octubre suman 200.
   ● 15%: Distingue los requisitos reales del refresco y el grano de cuenta-mes de
     los eventos individuales.
