Clave Act. Día 17 - Marcos de ventana y exclusión



Day 17 Answer
Key — Marcos de
ventana y
exclusión
Expected Result
La segunda fila inicial de John tiene 200 como suma de dos eventos; el promedio
que excluye la fila actual usa solo otras filas disponibles y da NULL cuando no hay
ninguna.
Reference Solution
   SELECT account_id, transaction_id, amount,

       SUM(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp,
transaction_id
                          ROWS BETWEEN 1 PRECEDING AND CURRENT ROW) AS
last_two_gross,
       AVG(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp,
transaction_id
                          ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED
FOLLOWING
                          EXCLUDE CURRENT ROW) AS other_movements_average
FROM core.transactions ORDER BY account_id, tx_timestamp, transaction_id;
Lectura de la solución: Un analista compara la suma móvil de los dos últimos
eventos con el promedio de los demás eventos de la misma cuenta. La primera
medida usa ROWS BETWEEN 1 PRECEDING AND CURRENT ROW; la segunda considera la
partición completa con EXCLUDE CURRENT ROW. En una cuenta con un solo evento, el
promedio de las otras filas es NULL.



Common Valid Variations
Se acepta un marco equivalente si se declara el criterio de pares y el reporte del
proyecto conserva sus seis eventos; la prueba VALUES no reemplaza esa consulta.


Common Mistakes
Usar para el promedio un marco que termina en la fila actual compara únicamente
con observaciones anteriores. Convertir su resultado NULL en cero hace parecer que
existían otros eventos de importe nulo.


Grading Rubric
   ● 35%: Sobre los movimientos reales, ordena cada cuenta por tx_timestamp y
     transaction_id y calcula la suma de las dos filas más recientes mediante
     ROWS.
   ● 30%: Calcula el promedio de las demás observaciones de cada cuenta con
     EXCLUDE CURRENT ROW y un marco completo.
   ● 20%: Comprueba el valor 200 de la segunda observación de John y el NULL
     del promedio para una cuenta con un solo evento.
   ● 15%: Define el marco completo de la comparación, excluye la fila actual e
     interpreta un marco vacío como ausencia de observaciones.
