Clave Act. 27 — RBAC y seguridad por fila en cuentas



Day 27 Answer
Key — RBAC y
seguridad por fila
en cuentas
Expected Result
Sin customer_id de contexto el rol ve cero cuentas. Con John ve ACCT-1001 y
ACCT-1002, y no ve la cuenta de Jane.


Reference Solution
   DO $$ BEGIN

 IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='omnibank_app') THEN
   CREATE ROLE omnibank_app NOLOGIN NOBYPASSRLS;
 END IF;
END $$;
GRANT USAGE ON SCHEMA core TO omnibank_app;
GRANT SELECT ON core.accounts TO omnibank_app;
ALTER TABLE core.accounts ENABLE ROW LEVEL SECURITY;
CREATE POLICY account_owner_select ON core.accounts FOR SELECT TO omnibank_app
USING
(customer_id=NULLIF(current_setting('omnibank.customer_id',true),'')::uuid);
BEGIN;
SET LOCAL ROLE omnibank_app;
SELECT COUNT(*) AS without_context FROM core.accounts;
SELECT set_config('omnibank.customer_id','11111111-1111-1111-1111-
111111111111',true);
SELECT account_number,customer_id FROM core.accounts ORDER BY account_number;
ROLLBACK;
Lectura de la solución: El rol consulta cuentas bajo la política de lectura: sin
contexto obtiene cero filas y con John ve sus dos cuentas. El ROLLBACK elimina el
parámetro local de sesión. La política de actualización y WITH CHECK se agregan
en la tarea, donde se prueba también el intento sobre Jane.


Common Valid Variations
Se acepta una política separada de SELECT y UPDATE si produce el mismo
aislamiento y el rol de prueba carece de vías para leer o escribir otras cuentas.


Common Mistakes
Probar como dueño de la tabla puede eludir RLS; olvidar WITH CHECK o dejar un
contexto anterior en la sesión invalida la interpretación del ensayo.


Grading Rubric
   ● 35%: Crea el rol de acceso limitado y concede solo los permisos necesarios
     para la prueba. Activa ROW LEVEL SECURITY en core.accounts y define
     una política que compare customer_id con el UUID del contexto de sesión.
   ● 30%: Como rol sujeto a la política, ejecuta una consulta sin contexto y
     después con el UUID de John. Proyecta account_number y customer_id para
     comprobar el aislamiento.
   ● 20%: Comprueba el resultado con datos reproducibles: Sin customer_id de
     contexto el rol ve cero cuentas. Con John ve ACCT-1001 y ACCT-1002, y no
     ve la cuenta de Jane.
   ● 15%: Reconoce y evita este error: probar como dueño de la tabla puede
     eludir RLS y dejar un contexto anterior en la sesión invalida el ensayo.
