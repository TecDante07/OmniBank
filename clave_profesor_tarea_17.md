Clave Tar. Día 17 - Extensión de Marcos de ventana y
exclusión



Day 17 Answer
Key — Extensión
de Marcos de
ventana y
exclusión
Expected Result
La consulta del proyecto conserva seis eventos. La muestra diagnóstica produce
ROWS 10, 30, 60 y RANGE 30, 30, 60.


Reference Solution
   -- Entrega principal: extensión del reporte de ventanas sobre OmniBank.

SELECT account_id, transaction_id, tx_timestamp, amount,
       SUM(amount) OVER (
         PARTITION BY account_id ORDER BY tx_timestamp, transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS rows_total,
       SUM(amount) OVER (
         PARTITION BY account_id ORDER BY tx_timestamp
         RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS range_total
FROM core.transactions
ORDER BY account_id, tx_timestamp, transaction_id;


-- Control diagnóstico aislado: dos filas comparten marca temporal.
WITH sample(id, at_time, amount) AS (
 VALUES (1, TIMESTAMPTZ '2026-09-01 10:00+00',10::numeric),
        (2, TIMESTAMPTZ '2026-09-01 10:00+00',20::numeric),
        (3, TIMESTAMPTZ '2026-09-02 10:00+00',30::numeric)
)
SELECT id, amount,
 SUM(amount) OVER (ORDER BY at_time,id ROWS BETWEEN UNBOUNDED PRECEDING AND
CURRENT ROW) AS rows_total,
 SUM(amount) OVER (ORDER BY at_time RANGE BETWEEN UNBOUNDED PRECEDING AND
CURRENT ROW) AS range_total
FROM sample ORDER BY id;
Lectura de la solución: El equipo quiere una versión auditable del reporte: para
cada movimiento OmniBank debe verse el acumulado por filas y el acumulado por
marca temporal, además de una prueba pequeña que muestre por qué ambos
pueden diferir. La muestra de pares es evidencia del comportamiento de la ventana;
la entrega principal sigue siendo la consulta sobre core.transactions.


Common Valid Variations
Se acepta un marco equivalente si se declara el criterio de pares y el reporte del
proyecto conserva sus seis eventos; la prueba VALUES no reemplaza esa consulta.


Common Mistakes
Agregar transaction_id al ORDER BY de RANGE elimina el empate que debía
demostrarse; entregar solo la muestra VALUES deja sin extensión al reporte
OmniBank.


Grading Rubric
  ● 35%: Extiende el reporte de la actividad con un acumulado ROWS y otro
    RANGE por account_id. En el primero usa tx_timestamp y transaction_id
    como orden total; en el segundo usa solo tx_timestamp para que los pares
    compartan marco.
  ● 30%: Conserva el reporte sobre las seis transacciones reales de OmniBank y
    verifica que ambos acumulados coinciden allí cuando no hay marcas
    temporales empatadas dentro de una cuenta.
  ● 20%: Comprueba el resultado con datos reproducibles: La consulta del
    proyecto conserva seis eventos. La muestra diagnóstica produce ROWS 10,
    30, 60 y RANGE 30, 30, 60.
  ● 15%: Reconoce y evita este error: Agregar transaction_id al ORDER BY de
    RANGE elimina el empate que debía demostrarse; entregar solo la muestra
    VALUES deja sin extensión al reporte OmniBank.
