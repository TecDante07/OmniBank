Clave Tar. Día 18 - Extensión de Agregaciones OLAP
sobre dimensiones reales



Day 18 Answer
Key — Extensión
de Agregaciones
OLAP sobre
dimensiones reales
Expected Result
Antes del ajuste auditado del día 24, el total general de cuentas activas es 19950;
debe coincidir con el SUM directo.


Reference Solution
   SELECT GROUPING(currency,account_type) AS subtotal_level,

       currency, account_type, COUNT(*) AS account_count, SUM(balance) AS
balance_total
FROM core.accounts WHERE is_active
GROUP BY CUBE(currency,account_type)
ORDER BY subtotal_level,currency,account_type;
SELECT SUM(balance) AS direct_total FROM core.accounts WHERE is_active;
Lectura de la solución: El comité de productos solicita todos los cruces posibles
de las dos dimensiones existentes, incluso subtotales por tipo que un ROLLUP de
moneda primero no entrega. La tarea extiende el tablero de la actividad mediante
CUBE y conserva una comprobación numérica independiente.


Common Valid Variations
Se acepta GROUPING SETS equivalente a ROLLUP o CUBE si contiene
exactamente los niveles solicitados y etiqueta correctamente el total general.


Common Mistakes
Sumar detalle y subtotales multiplica saldos; identificar subtotales solo por NULL
puede confundir datos originales y niveles de agrupación.


Grading Rubric
   ● 35%: Ejecuta CUBE(currency, account_type) sobre las cuentas activas y
     proyecta las dos dimensiones, suma de balance y marcas GROUPING.
   ● 30%: Distingue filas de detalle, subtotal por moneda, subtotal por tipo y total
     general mediante las marcas, no mediante etiquetas adivinadas desde NULL.
   ● 20%: Comprueba el resultado con datos reproducibles: Antes del ajuste
     auditado del día 24, el total general de cuentas activas es 19950; debe
     coincidir con el SUM directo.
   ● 15%: Reconoce y evita este error: Sumar detalle y subtotales multiplica
     saldos; identificar subtotales solo por NULL puede confundir datos originales
     y niveles de agrupación.
