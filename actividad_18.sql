-- Actividad 18: ROLLUP y GROUPING SETS sobre dimensiones reales.
SELECT currency,account_type,SUM(balance) AS saldo_activo,
       GROUPING(currency) AS g_currency,GROUPING(account_type) AS g_account_type,
       GROUPING(currency,account_type) AS nivel
FROM core.accounts WHERE is_active
GROUP BY ROLLUP(currency,account_type)
ORDER BY GROUPING(currency),currency,GROUPING(account_type),account_type;

SELECT currency,account_type,SUM(balance) AS saldo_activo,
       GROUPING(currency) AS g_currency,GROUPING(account_type) AS g_account_type
FROM core.accounts WHERE is_active
GROUP BY GROUPING SETS ((currency,account_type),(currency),())
ORDER BY GROUPING(currency),currency,GROUPING(account_type),account_type;

SELECT SUM(balance) AS saldo_activo_directo FROM core.accounts WHERE is_active;