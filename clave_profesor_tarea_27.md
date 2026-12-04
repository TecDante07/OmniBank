Clave Tar. 27 — Extensión de RBAC y seguridad por fila en
cuentas



Day 27 Answer
Key — Extensión
de RBAC y
seguridad por fila
en cuentas
Expected Result
John ve dos cuentas; puede ensayar una actualización de ACCT-1001 y no modifica
ACCT-2001. El rollback conserva el estado anterior.


Reference Solution
   GRANT UPDATE (balance,updated_at) ON core.accounts TO omnibank_app;

CREATE POLICY account_owner_update ON core.accounts FOR UPDATE TO omnibank_app
USING
(customer_id=NULLIF(current_setting('omnibank.customer_id',true),'')::uuid AND
is_active)
WITH CHECK
(customer_id=NULLIF(current_setting('omnibank.customer_id',true),'')::uuid AND
is_active);


-- Prueba aislada del comportamiento esperado.
BEGIN;
SET LOCAL ROLE omnibank_app;
DO $$
DECLARE n integer;
BEGIN
 SELECT COUNT(*) INTO n FROM core.accounts;
 ASSERT n=0, 'RLS without context';
 PERFORM set_config('omnibank.customer_id','11111111-1111-1111-1111-
111111111111',true);
 SELECT COUNT(*) INTO n FROM core.accounts;
 ASSERT n=2, 'RLS own accounts';
 UPDATE core.accounts SET balance=balance+1 WHERE account_number='ACCT-1001';
 GET DIAGNOSTICS n=ROW_COUNT;
 ASSERT n=1, 'owner UPDATE';
 UPDATE core.accounts SET balance=balance+1 WHERE account_number='ACCT-2001';
 GET DIAGNOSTICS n=ROW_COUNT;
 ASSERT n=0, 'foreign UPDATE';
END $$;
ROLLBACK;
SELECT account_number,balance FROM core.accounts WHERE
account_number='ACCT-1001';
BEGIN;
SET LOCAL ROLE omnibank_app;
SELECT COUNT(*) AS without_context_again FROM core.accounts;
ROLLBACK;
Lectura de la solución: El control de lectura debe ampliarse a una prueba de
actualización. El rol puede modificar una cuenta propia en una transacción
reversible, pero no una cuenta de otra persona. La tarea verifica la política y los
permisos concedidos sin alterar los datos que necesita el cierre analítico.


Common Valid Variations
Se acepta una política separada de SELECT y UPDATE si produce el mismo
aislamiento y el rol de prueba carece de vías para leer o escribir otras cuentas.
Common Mistakes
Probar como dueño de la tabla puede eludir RLS; olvidar WITH CHECK o dejar un
contexto anterior en la sesión invalida la interpretación del ensayo.


Grading Rubric
   ● 35%: Abre una transacción de prueba con el rol limitado y el contexto de
     John. Comprueba que SELECT devuelve sus dos cuentas y que una
     actualización controlada de ACCT-1001 es visible dentro de esa transacción.
   ● 30%: Intenta actualizar ACCT-2001 y observa que la política no permite
     modificar la fila de Jane. Comprueba que la consulta visible no la expone.
   ● 20%: Comprueba el resultado con datos reproducibles: John ve dos cuentas;
     puede ensayar una actualización de ACCT-1001 y no modifica ACCT-2001.
     El rollback conserva el estado anterior.
   ● 15%: Reconoce y evita este error: Probar como dueño de la tabla puede
     eludir RLS; olvidar WITH CHECK o dejar un contexto anterior en la sesión
     invalida la interpretación del ensayo.
