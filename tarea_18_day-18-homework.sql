-- OmniBank | tarea 18: Extensión de Agregaciones OLAP sobre
-- Transcripción de Reference Solution en Claves.docx.
-- Expected Result y Grading Rubric: clave_profesor_tarea_18.md

SELECT GROUPING(currency,account_type) AS subtotal_level,

       currency, account_type, COUNT(*) AS account_count, SUM(balance) AS
balance_total
FROM core.accounts WHERE is_active
GROUP BY CUBE(currency,account_type)
ORDER BY subtotal_level,currency,account_type;
SELECT SUM(balance) AS direct_total FROM core.accounts WHERE is_active;
