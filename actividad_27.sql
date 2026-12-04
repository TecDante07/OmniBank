-- Actividad 27: rol de aplicación y RLS de lectura por titular.
DO $$
BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='omnibank_app') THEN
  CREATE ROLE omnibank_app NOLOGIN NOSUPERUSER NOBYPASSRLS;
 END IF;
END;
$$;
GRANT USAGE ON SCHEMA core TO omnibank_app;
GRANT SELECT ON core.accounts TO omnibank_app;
ALTER TABLE core.accounts ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS accounts_select_by_customer ON core.accounts;
CREATE POLICY accounts_select_by_customer ON core.accounts
FOR SELECT TO omnibank_app
USING(customer_id=NULLIF(current_setting('omnibank.customer_id',true),'')::uuid);

BEGIN;
SET LOCAL ROLE omnibank_app;
SELECT set_config('omnibank.customer_id','',true) AS contexto_vacio;
SELECT COUNT(*) AS filas_sin_contexto FROM core.accounts;
SELECT set_config('omnibank.customer_id','11111111-1111-1111-1111-111111111111',true) AS contexto_john;
SELECT account_number,customer_id FROM core.accounts ORDER BY account_number;
ROLLBACK;
-- Ejecutar como rol sujeto a RLS, no como propietario/superusuario.