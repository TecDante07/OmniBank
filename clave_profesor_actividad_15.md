Clave Act. Día 15 - Ventanas de comparación y volumen
acumulado



Day 15 Answer
Key — Ventanas
de comparación y
volumen
acumulado
Expected Result
La semilla produce cuatro filas. Para John el volumen acumulado de su cuenta
avanza de 150 a 200 en orden temporal.


Reference Solution
   -- Una fila por evento: la media se calcula dentro de cada cuenta.

SELECT t.transaction_id,a.account_number,t.tx_timestamp,t.amount,
       ROUND(AVG(t.amount) OVER (PARTITION BY t.account_id),2) AS
account_average,
       SUM(t.amount) OVER (
         PARTITION BY t.account_id
         ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_gross_volume
FROM core.transactions t
JOIN core.accounts a ON a.account_id=t.account_id
ORDER BY a.account_number,t.tx_timestamp,t.transaction_id;


SELECT COUNT(*) AS recorded_events FROM core.transactions;
SELECT a.account_number,t.amount,t.tx_timestamp
FROM core.transactions t JOIN core.accounts a USING(account_id)
WHERE a.account_number='ACCT-1001'
ORDER BY t.tx_timestamp,t.transaction_id;
Lectura de la solución: Analítica necesita comparar cada movimiento con otros de
su misma cuenta y observar cómo crece el volumen registrado. Un GROUP BY
reduciría varias filas a una sola y perdería el detalle cronológico. Las funciones de
ventana conservan cada evento, siempre que la partición y el orden representen la
pregunta correcta.


Common Valid Variations
Puede expresarse el marco mediante ROWS explícito o un acumulado equivalente
con orden total; se acepta distinto alias si se conserva una fila por evento.


Common Mistakes
PARTITION BY en la dimensión equivocada mezcla poblaciones; un orden temporal
sin desempate o un acumulado llamado saldo cambia la interpretación del reporte.


Grading Rubric
   ● 35%: Conserva una fila por movimiento y añade el promedio de amount de su
     account_id mediante AVG OVER con PARTITION BY.
   ● 30%: Calcula SUM(amount) OVER por cuenta en orden de tx_timestamp y
     transaction_id. Declara explícitamente el marco de filas para que el
     acumulado no dependa de pares de orden ambiguos.
   ● 20%: Comprueba el resultado con datos reproducibles: La semilla produce
     cuatro filas. Para John el volumen acumulado de su cuenta avanza de 150 a
     200 en orden temporal.
   ● 15%: Reconoce y evita este error: PARTITION BY en la dimensión
     equivocada mezcla poblaciones; un orden temporal sin desempate o un
     acumulado llamado saldo cambia la interpretación del reporte.
