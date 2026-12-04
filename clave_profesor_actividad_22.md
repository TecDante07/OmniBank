Clave Act. Día 22 — PL/pgSQL para métricas
reutilizables


Day 22 Answer
Key — PL/pgSQL
para métricas
reutilizables
Expected Result
Con los seis eventos disponibles desde el día 16, John devuelve 275 de volumen
bruto registrado. Una cuenta sin eventos o un titular sin cuenta produce cero según
el contrato, no NULL ambiguo.


Reference Solution
   CREATE OR REPLACE FUNCTION core.fn_customer_gross(p_customer_id uuid)

RETURNS numeric LANGUAGE plpgsql STABLE AS $$
DECLARE v_total numeric;
BEGIN
 SELECT COALESCE(SUM(t.amount),0) INTO v_total
 FROM core.accounts a LEFT JOIN core.transactions t USING (account_id)
 WHERE a.customer_id=p_customer_id;
 RETURN v_total;
END; $$;
SELECT core.fn_customer_gross('11111111-1111-1111-1111-111111111111');
SELECT c.email,core.fn_customer_gross(c.customer_id) AS function_volume,
       COALESCE(SUM(t.amount),0) AS direct_volume
FROM core.customers c LEFT JOIN core.accounts a USING (customer_id)
LEFT JOIN core.transactions t USING (account_id)
WHERE c.email IN ('john.doe@email.com','hlopez@email.com')
GROUP BY c.customer_id,c.email ORDER BY c.email;
Lectura de la solución: El equipo de aplicaciones repite dos cálculos simples en
varios reportes: volumen bruto de un titular y número de eventos de una cuenta.
Una función PL/pgSQL permite encapsular la consulta y definir qué devuelve
cuando no hay filas relacionadas. El contrato de entrada y salida debe ser explícito
para que otros módulos no interpreten un cero como saldo.


Common Valid Variations
Puede utilizarse RETURN QUERY o una expresión SQL equivalente si el contrato
de entrada, retorno y ausencia de filas es idéntico.


Common Mistakes
Una función que devuelve NULL para cuenta vacía contradice el resultado
esperado; llamarla saldo cuando suma eventos registrados cambia su significado.


Grading Rubric
   ● 35%: Define una función que reciba customer_id y obtenga el volumen bruto
     de sus cuentas mediante SELECT INTO. Declara el tipo de retorno y el
     tratamiento de ausencia con COALESCE.
   ● 30%: Prueba la función con John y con un cliente sin cuentas; compara cada
     valor con una agregación directa independiente.
   ● 20%: Comprueba el resultado con datos reproducibles: Con los seis eventos
     disponibles desde el día 16, John devuelve 275 de volumen bruto registrado.
     Una cuenta sin eventos o un titular sin cuenta produce cero según el contrato,
     no NULL ambiguo.
   ● 15%: Reconoce y evita este error: Una función que devuelve NULL para
     cuenta vacía contradice el resultado esperado; llamarla saldo cuando suma
     eventos registrados cambia su significado.
