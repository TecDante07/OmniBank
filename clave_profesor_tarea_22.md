Clave Tar. Día 22 — Extensión de PL/pgSQL para métricas
reutilizables
Day 22 Answer
Key — Extensión
de PL/pgSQL para
métricas
reutilizables
Expected Result
ACCT-3002 devuelve cero movimientos y el conteo directo coincide. La función
queda disponible para los reportes posteriores.


Reference Solution
   CREATE OR REPLACE FUNCTION core.fn_account_tx_count(p_account_id uuid)

RETURNS bigint LANGUAGE plpgsql STABLE AS $$
DECLARE v_count bigint;
BEGIN
 SELECT COUNT(*) INTO v_count FROM core.transactions WHERE
account_id=p_account_id;
 RETURN v_count;
END; $$;
SELECT core.fn_account_tx_count('dddddddd-dddd-dddd-dddd-dddddddddddd');
SELECT a.account_number,core.fn_account_tx_count(a.account_id) AS
function_count,
       (SELECT COUNT(*) FROM core.transactions t WHERE
t.account_id=a.account_id) AS direct_count
FROM core.accounts a WHERE a.account_number IN ('ACCT-3002','ACCT-1001')
ORDER BY a.account_number;
Lectura de la solución: El mismo conjunto de reportes necesita consultar el
número de movimientos por cuenta. La tarea extiende la biblioteca iniciada en la
actividad con una función de recuento que devuelve cero para una cuenta existente
sin eventos y compara su salida con COUNT directo.


Common Valid Variations
Puede utilizarse RETURN QUERY o una expresión SQL equivalente si el contrato
de entrada, retorno y ausencia de filas es idéntico.


Common Mistakes
Una función que devuelve NULL para cuenta vacía contradice el resultado
esperado; llamarla saldo cuando suma eventos registrados cambia su significado.


Grading Rubric
   ● 35%: Crea core.fn_account_tx_count con entrada de tipo UUID y retorno
     entero. Consulta transactions por account_id y captura el recuento mediante
     SELECT INTO.
   ● 30%: Llama la función para ACCT-3002 y para una cuenta con movimientos.
     Conserva las consultas directas COUNT(*) que permitan verificar ambas
     respuestas.
   ● 20%: Comprueba el resultado con datos reproducibles: ACCT-3002 devuelve
     cero movimientos y el conteo directo coincide. La función queda disponible
     para los reportes posteriores.
   ● 15%: Reconoce y evita este error: Una función que devuelve NULL para
     cuenta vacía contradice el resultado esperado; llamarla saldo cuando suma
     eventos registrados cambia su significado.
