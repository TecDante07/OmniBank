Clave Act. Día 24 — Auditoría CDC de cambios de balance



Day 24 Answer
Key — Auditoría
CDC de cambios
de balance
Expected Result
El ajuste de ACCT-3001 de 0 a 1 produce exactamente un evento de auditoría con
payload coherente. La actividad todavía no instala la guardia de movimientos.


Reference Solution
    CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE IF NOT EXISTS audit.universal_cdc_ledger (
 event_id bigserial PRIMARY KEY,
 source_table text NOT NULL,
 event_type text NOT NULL,
 record_id uuid NOT NULL,
 payload jsonb NOT NULL,
 recorded_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE OR REPLACE FUNCTION audit.fn_log_account_balance() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
BEGIN
 IF NEW.balance IS DISTINCT FROM OLD.balance THEN
     INSERT INTO
audit.universal_cdc_ledger(source_table,event_type,record_id,payload)
     VALUES('core.accounts','BALANCE_UPDATED',NEW.account_id,


jsonb_build_object('old_balance',OLD.balance,'new_balance',NEW.balance));
 END IF;
 RETURN NEW;
END; $$;
CREATE TRIGGER trg_log_account_balance AFTER UPDATE OF balance ON core.accounts
FOR EACH ROW EXECUTE FUNCTION audit.fn_log_account_balance();
SELECT a.account_number,a.balance AS before_balance,
         (SELECT COUNT(*) FROM audit.universal_cdc_ledger l
          WHERE l.record_id=a.account_id AND l.event_type='BALANCE_UPDATED') AS
before_events
FROM core.accounts a WHERE a.account_number='ACCT-3001';
-- Ajuste reproducible que deja un evento para la búsqueda del día 26.
UPDATE core.accounts SET balance=balance+1,updated_at=CURRENT_TIMESTAMP
WHERE account_number='ACCT-3001' AND balance=0;
SELECT event_id,event_type,record_id,payload,recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' ORDER BY event_id;
-- Una asignación sin cambio no debe generar otro evento.
UPDATE core.accounts SET balance=balance WHERE account_number='ACCT-3001';
SELECT COUNT(*) AS balance_events_after_noop
FROM audit.universal_cdc_ledger WHERE event_type='BALANCE_UPDATED';
Lectura de la solución: Auditoría necesita conservar evidencia de cambios de
balance sin sustituir las cuatro tablas financieras. El ledger auxiliar registra tabla de
origen, tipo de evento, id de fila, payload JSONB y momento de registro. Un trigger
AFTER UPDATE documenta el cambio confirmado; una guardia distinta impide
UPDATE o DELETE de movimientos ya existentes.
Common Valid Variations
Se acepta JSONB con claves adicionales y otro nombre de función si el ledger
mantiene sus columnas públicas y registra exactamente el cambio esperado.


Common Mistakes
Un trigger sin condición de cambio de balance puede registrar actualizaciones
irrelevantes; una guardia instalada después de la prueba no protege el evento
ensayado.


Grading Rubric
   ● 35%: Crea el esquema audit y la tabla universal_cdc_ledger con su contrato
     explícito antes de definir el trigger. Identifica qué columnas son metadatos y
     cuál contiene el JSONB del cambio.
   ● 30%: Define la función de auditoría y asóciala a cambios de balance en
     core.accounts mediante AFTER UPDATE. Prueba un ajuste controlado e
     inspecciona una sola nueva fila del ledger.
   ● 20%: Comprueba el resultado con datos reproducibles: El ajuste de
     ACCT-3001 de 0 a 1 produce exactamente un evento de auditoría con
     payload coherente. La actividad todavía no instala la guardia de movimientos.
   ● 15%: Reconoce y evita este error: Un trigger sin condición de cambio de
     balance puede registrar actualizaciones irrelevantes; una guardia instalada
     después de la prueba no protege el evento ensayado.
