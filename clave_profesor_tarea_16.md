Clave Tar. Día 16 - Extensión de Ranking, cuantiles y LAG



Day 16 Answer
Key — Extensión
de Ranking,
cuantiles y LAG
Expected Result
Se observan cinco grupos cuenta-mes: tres de septiembre y dos de octubre. Ambas
filas de octubre tienen un volumen anterior observado.


Reference Solution
   WITH monthly AS (

 SELECT account_id, date_trunc('month',tx_timestamp)::date AS month,
SUM(amount) AS gross_volume
 FROM core.transactions GROUP BY account_id,
date_trunc('month',tx_timestamp)::date
), compared AS (
 SELECT *, LAG(month) OVER w AS previous_month,
           LAG(gross_volume) OVER w AS previous_volume
 FROM monthly WINDOW w AS (PARTITION BY account_id ORDER BY month)
)
SELECT account_id, month, gross_volume, previous_month, previous_volume,
       gross_volume - previous_volume AS observed_month_delta,
       (previous_month = (month - INTERVAL '1 month')::date) AS
consecutive_month
FROM compared ORDER BY account_id, month;
SELECT date_trunc('month',tx_timestamp)::date AS month,
       COUNT(*) AS event_count,COUNT(DISTINCT account_id) AS
account_month_groups
FROM core.transactions GROUP BY 1 ORDER BY 1;
Lectura de la solución: Con la carga de octubre disponible, el área de análisis
solicita comparar cada cuenta-mes observado con su mes anterior observado. Es
una extensión directa de LAG: primero se obtiene un volumen mensual por cuenta y
luego se ordenan esos grupos; no se compara una fila de movimiento con una fila
de mes.


Common Valid Variations
Se acepta ROW_NUMBER como desempate auxiliar si DENSE_RANK y NTILE
siguen calculándose sobre el grano correcto y LAG ordena los meses de forma
estable.


Common Mistakes
Aplicar ranking antes de agrupar cambia la población; LAG sobre eventos no
produce una comparación mensual.
Grading Rubric
   ● 35%: Agrupa los movimientos por account_id y mes usando date_trunc;
     conserva la clave de cuenta y el inicio de mes como grano del resultado.
   ● 30%: Aplica LAG al volumen mensual dentro de cada cuenta y ordena por
     mes. Distingue un mes anterior observado de un mes calendario sin datos,
     que no aparece automáticamente.
   ● 20%: Comprueba el resultado con datos reproducibles: Se observan cinco
     grupos cuenta-mes: tres de septiembre y dos de octubre. Ambas filas de
     octubre tienen un volumen anterior observado.
   ● 15%: Reconoce y evita este error: Aplicar ranking antes de agrupar cambia la
     población; LAG sobre eventos no produce una comparación mensual.
