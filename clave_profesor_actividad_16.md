Clave Act. Día 16 - Ranking, cuantiles y LAG



Day 16 Answer
Key — Ranking,
cuantiles y LAG
Expected Result
El ranking conserva una fila por cuenta. En cada partición temporal la primera
observación carece de anterior y devuelve NULL.


Reference Solution
   -- Carga incremental con identificadores estables: repetirla no duplica
eventos.
INSERT INTO
core.transactions(transaction_id,account_id,tx_type,amount,tx_timestamp,descrip
tion)
VALUES
 ('10000000-0000-0000-0000-000000000005',
  'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','WITHDRAWAL',75,
  '2026-10-01 10:00+00','Retiro histórico de octubre'),
 ('10000000-0000-0000-0000-000000000006',
    'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb','DEPOSIT',125,
    '2026-10-02 10:00+00','Depósito histórico de octubre')
ON CONFLICT (transaction_id) DO NOTHING;


-- Una fila por cuenta activa, incluso si no tiene eventos.
WITH account_volume AS (
 SELECT a.account_id,a.account_number,a.currency,
         COALESCE(SUM(t.amount),0) AS gross_volume
 FROM core.accounts a
 LEFT JOIN core.transactions t ON t.account_id=a.account_id
 WHERE a.is_active
 GROUP BY a.account_id,a.account_number,a.currency
)
SELECT account_number,currency,gross_volume,
        DENSE_RANK() OVER (PARTITION BY currency ORDER BY gross_volume DESC) AS
volume_rank,
        NTILE(4) OVER (PARTITION BY currency ORDER BY gross_volume
DESC,account_id) AS volume_quartile
FROM account_volume
ORDER BY currency,volume_rank,account_number;


SELECT account_id,transaction_id,amount,
        LAG(amount) OVER (PARTITION BY account_id ORDER BY
tx_timestamp,transaction_id) AS previous_amount,
        LEAD(amount) OVER (PARTITION BY account_id ORDER BY
tx_timestamp,transaction_id) AS next_amount
FROM core.transactions
ORDER BY account_id,tx_timestamp,transaction_id;


SELECT COUNT(*) AS events_after_load FROM core.transactions;
Lectura de la solución: La mesa de seguimiento quiere saber qué cuentas
concentran volumen y cómo se comparan sus meses registrados. Para que LAG
tenga un mes anterior observable, este día añade dos eventos de octubre con
identificadores estables; las consultas posteriores deben usar esa ampliación sin
cargarla de nuevo cada vez.


Common Valid Variations
Se acepta ROW_NUMBER como desempate auxiliar si DENSE_RANK y NTILE
siguen calculándose sobre el grano correcto y LAG ordena los meses de forma
estable.


Common Mistakes
Aplicar ranking antes de agrupar cambia la población; LAG sobre eventos no
produce una comparación mensual.


Grading Rubric
   ● 35%: Aplica la carga incremental de los dos movimientos de octubre indicada
     en la actividad y comprueba que los identificadores no se duplican al
     reintentarla.
   ● 30%: Agrupa el volumen por cuenta antes de calcular DENSE_RANK.
     Mantén una sola fila por cuenta para que el ranking compare cuentas, no
     movimientos individuales.
   ● 20%: Comprueba el resultado con datos reproducibles: El ranking conserva
     una fila por cuenta. En cada partición temporal la primera observación carece
     de anterior y devuelve NULL.
   ● 15%: Reconoce y evita este error: Aplicar ranking antes de agrupar cambia la
     población; LAG sobre eventos no produce una comparación mensual.
