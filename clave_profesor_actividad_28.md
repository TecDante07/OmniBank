Clave Act. 28 — Cierre analítico: flujo registrado y
velocidad



Day 28 Answer
Key — Cierre
analítico: flujo
registrado y
velocidad
Expected Result
John tiene flujo neto registrado -275 y dos eventos en la ventana indicada de
septiembre. Humberto aparece con cero cuentas y flujo cero.


Reference Solution
   CREATE OR REPLACE VIEW analytics.vw_account_recorded_flow AS

SELECT t.transaction_id,t.account_id,t.tx_timestamp,t.tx_type,t.amount,
       core.fn_signed_amount(t.tx_type,t.amount) AS signed_flow,
       SUM(t.amount) OVER (
         PARTITION BY t.account_id ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_gross_volume,
       COUNT(*) OVER (
         PARTITION BY t.account_id ORDER BY t.tx_timestamp
         RANGE BETWEEN INTERVAL '72 hours' PRECEDING AND CURRENT ROW
       ) AS events_72h
FROM core.transactions t;


SELECT a.account_number,v.transaction_id,v.events_72h
FROM analytics.vw_account_recorded_flow v
JOIN core.accounts a USING(account_id)
WHERE a.account_number='ACCT-1001'
  AND v.tx_timestamp=TIMESTAMPTZ '2026-09-03 10:00+00';


-- Las cuentas distintas se preagregan; DISTINCT no se usa dentro de OVER.
WITH account_counts AS (
 SELECT customer_id,COUNT(DISTINCT account_id) AS account_count
 FROM core.accounts GROUP BY customer_id
), customer_flow AS (
 SELECT a.customer_id,COALESCE(SUM(t.amount),0) AS gross_volume,
        COALESCE(SUM(core.fn_signed_amount(t.tx_type,t.amount)),0) AS
net_recorded_flow
 FROM core.accounts a LEFT JOIN core.transactions t USING(account_id)
 GROUP BY a.customer_id
)
SELECT c.email,COALESCE(ac.account_count,0) AS account_count,
       COALESCE(cf.gross_volume,0) AS gross_volume,
       COALESCE(cf.net_recorded_flow,0) AS net_recorded_flow
FROM core.customers c
LEFT JOIN account_counts ac USING(customer_id)
LEFT JOIN customer_flow cf USING(customer_id)
ORDER BY c.email;


-- Duplicados lógicos solo en staging de ejemplo; la fuente está en FROM.
WITH staging(event_key,delivery_id,received_at) AS (
 VALUES ('E1',1,TIMESTAMPTZ '2026-09-01 10:00+00'),
        ('E1',2,TIMESTAMPTZ '2026-09-01 10:01+00'),
        ('E2',3,TIMESTAMPTZ '2026-09-02 10:00+00')
), ranked AS (
 SELECT event_key,delivery_id,
        ROW_NUMBER() OVER (
          PARTITION BY event_key ORDER BY received_at DESC,delivery_id DESC
        ) AS rn
 FROM staging
)
SELECT event_key,delivery_id FROM ranked WHERE rn=1 ORDER BY event_key;
Lectura de la solución: El cierre del curso reúne reportes por titular y cuenta para
una revisión de portafolio. Hay que deduplicar eventos por una clave real, calcular
actividad reciente y contar cuentas distintas sin usar COUNT(DISTINCT ...) OVER,
que PostgreSQL 16 no admite. El flujo registrado asigna signo según tx_type; aun
así no equivale al balance almacenado porque la semilla contiene solo una parte del
historial.


Common Valid Variations
Se acepta preagregar cuentas distintas en otra CTE o subconsulta por cliente; el
resultado debe mantener a Humberto y separar volumen bruto, flujo con signo y
balance almacenado.


Common Mistakes
COUNT(DISTINCT) OVER no compila en PostgreSQL 16; sumar todos los importes
como entrada positiva confunde flujo con volumen y no representa un saldo.
Grading Rubric
  ● 35%: Construye la vista o CTE de eventos sobre las columnas reales y
    reserva la muestra de reintentos para ilustrar la deduplicación.
  ● 30%: Calcula el flujo registrado con signo para DEPOSIT, WITHDRAWAL y
    TRANSFER conforme al punto de vista de la cuenta asociada. Mantén
    separado el volumen bruto de importes positivos.
  ● 20%: Comprueba el resultado con datos reproducibles: John tiene flujo neto
    registrado -275 y dos eventos en la ventana indicada de septiembre.
    Humberto aparece con cero cuentas y flujo cero.
  ● 15%: Reconoce y evita este error: COUNT(DISTINCT) OVER no compila en
    PostgreSQL 16; sumar todos los importes como entrada positiva confunde
    flujo con volumen y no representa un saldo.
