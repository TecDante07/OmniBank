Clave Act. Día 21 — Vistas y materialización de
movimientos



Day 21 Answer
Key — Vistas y
materialización de
movimientos
Expected Result
La vista normal contiene cinco cuentas, incluidas dos sin movimientos. La
materializada tiene cinco grupos cuenta-mes: tres de septiembre y dos de octubre,
porque la carga de octubre se añadió en el día 16.


Reference Solution
   CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT a.account_id,a.account_number,c.email,COUNT(t.transaction_id) AS
tx_count,
       COALESCE(SUM(t.amount),0) AS gross_volume
FROM core.accounts a JOIN core.customers c USING (customer_id)
LEFT JOIN core.transactions t USING (account_id)
GROUP BY a.account_id,a.account_number,c.email;


CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_monthly_account_volume AS
SELECT account_id,date_trunc('month',tx_timestamp)::date AS month,
       COUNT(*) AS tx_count,SUM(amount) AS gross_volume
FROM core.transactions
GROUP BY account_id,date_trunc('month',tx_timestamp)::date
WITH DATA;
CREATE UNIQUE INDEX IF NOT EXISTS uq_mv_monthly_account_volume
ON analytics.mv_monthly_account_volume(account_id,month);
SELECT account_id,month,tx_count,gross_volume
FROM analytics.mv_monthly_account_volume ORDER BY account_id,month;
Lectura de la solución: Los analistas repiten un reporte de actividad por cuenta y
otro mensual. El primero debe reflejar inmediatamente los cambios de las tablas; el
segundo puede almacenarse como una instantánea que se refresca en momentos
definidos. Esta distinción determina cuándo usar una vista normal y cuándo una
materializada, así como qué índice único necesita un refresco concurrente.


Common Valid Variations
Se acepta otra clave única que identifique de forma estable cada grupo cuenta-mes;
la comprobación debe mostrar los mismos cinco grupos y totales.


Common Mistakes
El refresco concurrente exige una vista ya poblada y un índice único sobre columnas
que cubra todas sus filas. Confundir grupos materializados con eventos individuales
altera el resultado.


Grading Rubric
   ● 35%: Crea el esquema analytics si aún no existe y define la vista de actividad
     por cuenta con el grano de accounts. Usa LEFT JOIN a un agregado de
     movimientos para conservar las cinco cuentas.
   ● 30%: Define una vista materializada de volumen por cuenta y mes a partir de
     tx_timestamp; sus filas representan grupos observados, no meses vacíos
     inventados.
   ● 20%: Comprueba el resultado con datos reproducibles: La vista normal
     contiene cinco cuentas, incluidas dos sin movimientos. La materializada tiene
     cinco grupos cuenta-mes: tres de septiembre y dos de octubre, porque la
     carga de octubre se añadió en el día 16.
   ● 15%: Comprueba los requisitos reales del refresco concurrente y distingue
     grupos materializados de eventos individuales.
