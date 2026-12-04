-- Tarea 18: CUBE sobre currency y account_type.
SELECT currency,account_type,SUM(balance) AS saldo_activo,
       GROUPING(currency) AS g_currency,GROUPING(account_type) AS g_account_type,
       CASE GROUPING(currency,account_type)
         WHEN 0 THEN 'DETALLE MONEDA-TIPO'
         WHEN 1 THEN 'SUBTOTAL POR MONEDA'
         WHEN 2 THEN 'SUBTOTAL POR TIPO'
         WHEN 3 THEN 'TOTAL GENERAL'
       END AS nivel
FROM core.accounts WHERE is_active
GROUP BY CUBE(currency,account_type)
ORDER BY GROUPING(currency),currency,GROUPING(account_type),account_type;

SELECT SUM(balance) AS saldo_activo_directo FROM core.accounts WHERE is_active;
-- Comparar solo la fila total general (g_currency=1 y g_account_type=1).