Clave Act. Día 18 - Agregaciones OLAP sobre dimensiones
reales



Day 18 Answer
Key —
Agregaciones
OLAP sobre
dimensiones reales
Expected Result
La fila de total general coincide con la suma directa del balance de cuentas activas.
Las filas de subtotal se reconocen con GROUPING y no se atribuyen a sucursales.


Reference Solution
   SELECT CASE WHEN GROUPING(currency)=1 THEN 'TODAS' ELSE currency::text END
AS currency,
       CASE WHEN GROUPING(account_type)=1 THEN 'TODOS' ELSE account_type::text
END AS account_type,
       GROUPING(currency,account_type) AS subtotal_level, SUM(balance) AS
balance_total
FROM core.accounts WHERE is_active
GROUP BY ROLLUP(currency,account_type) ORDER BY
GROUPING(currency,account_type),currency,account_type;


SELECT CASE WHEN GROUPING(currency)=1 THEN 'TODAS' ELSE currency::text END AS
currency,
       CASE WHEN GROUPING(account_type)=1 THEN 'TODOS' ELSE account_type::text
END AS account_type,
       GROUPING(currency,account_type) AS subtotal_level,SUM(balance) AS
balance_total
FROM core.accounts WHERE is_active
GROUP BY GROUPING SETS ((currency,account_type),(currency),())
ORDER BY GROUPING(currency,account_type),currency,account_type;
SELECT SUM(balance) AS direct_total FROM core.accounts WHERE is_active;
Lectura de la solución: Finanzas necesita subtotales por moneda y tipo de cuenta
sin mantener una consulta separada para cada nivel de agregación. El catálogo real
contiene estas dos dimensiones; no hay sucursales ni regiones. ROLLUP,
GROUPING SETS y CUBE permiten explorar los niveles de resumen, siempre que
una fila total no se confunda con un valor NULL de origen.


Common Valid Variations
Se acepta GROUPING SETS equivalente a ROLLUP o CUBE si contiene
exactamente los niveles solicitados y etiqueta correctamente el total general.


Common Mistakes
Sumar detalle y subtotales multiplica saldos; identificar subtotales solo por NULL
puede confundir datos originales y niveles de agrupación.
Grading Rubric
  ● 35%: Filtra cuentas activas antes de agregar y determina el total directo de
    balance como control. Declara las dimensiones currency y account_type que
    sí existen en accounts.
  ● 30%: Construye un ROLLUP que devuelva detalle, subtotales y total general.
    Usa GROUPING para etiquetar el nivel de cada fila sin depender de que una
    columna aparezca NULL.
  ● 20%: Comprueba el resultado con datos reproducibles: La fila de total general
    coincide con la suma directa del balance de cuentas activas. Las filas de
    subtotal se reconocen con GROUPING y no se atribuyen a sucursales.
  ● 15%: Reconoce y evita este error: Sumar detalle y subtotales multiplica
    saldos; identificar subtotales solo por NULL puede confundir datos originales
    y niveles de agrupación.
