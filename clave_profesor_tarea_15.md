Clave Tar. Día 15 - Extensión de Ventanas de comparación
y volumen acumulado



Day 15 Answer
Key — Extensión
de Ventanas de
comparación y
volumen
acumulado
Expected Result
Las cuatro filas permanecen. La media de ACCT-1001 es 100 y la media de los
cuatro movimientos USD es 200.


Reference Solution
   SELECT t.transaction_id, a.account_number, a.currency, t.amount,

       ROUND(AVG(t.amount) OVER (PARTITION BY t.account_id),2) AS
account_average,
       ROUND(AVG(t.amount) OVER (PARTITION BY a.currency),2) AS
currency_average,
       SUM(t.amount) OVER (PARTITION BY t.account_id ORDER BY
t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS
cumulative_gross_volume,
       ROUND(t.amount - AVG(t.amount) OVER (PARTITION BY t.account_id),2) AS
account_gap
FROM core.transactions t JOIN core.accounts a USING (account_id)
ORDER BY a.account_number, t.tx_timestamp, t.transaction_id;
SELECT account_id,ROUND(AVG(amount),2) AS account_average
FROM core.transactions WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
GROUP BY account_id;
SELECT a.currency,ROUND(AVG(t.amount),2) AS currency_average
FROM core.transactions t JOIN core.accounts a USING (account_id)
WHERE a.currency='USD' GROUP BY a.currency;
Lectura de la solución: El reporte por cuenta debe incorporar una referencia de
moneda para que el analista vea la diferencia entre la media local de una cuenta y la
media de todos los eventos en USD. La tarea añade esa ventana sin cambiar el
grano de movimiento construido en la actividad.


Common Valid Variations
Puede expresarse el marco mediante ROWS explícito o un acumulado equivalente
con orden total; se acepta distinto alias si se conserva una fila por evento.


Common Mistakes
PARTITION BY en la dimensión equivocada mezcla poblaciones; un orden temporal
sin desempate o un acumulado llamado saldo cambia la interpretación del reporte.


Grading Rubric
   ● 35%: Extiende la consulta de la actividad uniendo accounts por account_id
     para obtener currency sin multiplicar movimientos.
   ● 30%: Calcula en la misma fila AVG(amount) por cuenta y por moneda;
     conserva el acumulado temporal por cuenta y una clave estable de orden.
   ● 20%: Comprueba el resultado con datos reproducibles: Las cuatro filas
     permanecen. La media de ACCT-1001 es 100 y la media de los cuatro
     movimientos USD es 200.
   ● 15%: Reconoce y evita este error: PARTITION BY en la dimensión
     equivocada mezcla poblaciones; un orden temporal sin desempate o un
     acumulado llamado saldo cambia la interpretación del reporte.
