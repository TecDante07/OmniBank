-- Actividad 24: ledger CDC y trigger AFTER UPDATE de balance.
CREATE SCHEMA IF NOT EXISTS audit;
CREATE TABLE IF NOT EXISTS audit.universal_cdc_ledger (
 event_id bigserial PRIMARY KEY,
 source_table text NOT NULL,
 event_type text NOT NULL,
 record_id uuid NOT NULL,
 payload jsonb NOT NULL,
 recorded_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- SECURITY DEFINER permite registrar el evento aunque el usuario que actualiza
-- accounts no tenga permisos directos de INSERT sobre el ledger.
CREATE OR REPLACE FUNCTION audit.fn_capture_account_balance()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog
AS $$
BEGIN
 IF NEW.balance IS DISTINCT FROM OLD.balance THEN
  INSERT INTO audit.universal_cdc_ledger(source_table,event_type,record_id,payload)
  VALUES('core.accounts','BALANCE_UPDATED',NEW.account_id,
         jsonb_build_object('old_balance',OLD.balance,'new_balance',NEW.balance));
 END IF;
 RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_accounts_balance_cdc ON core.accounts;
CREATE TRIGGER trg_accounts_balance_cdc
AFTER UPDATE OF balance ON core.accounts
FOR EACH ROW EXECUTE FUNCTION audit.fn_capture_account_balance();

-- Ajuste reproducible: ACCT-3001 pasa de 0 a 1 y genera un evento CDC.
UPDATE core.accounts SET balance=1,updated_at=CURRENT_TIMESTAMP
WHERE account_number='ACCT-3001' AND balance=0;

SELECT event_id,source_table,event_type,record_id,payload,recorded_at
FROM audit.universal_cdc_ledger
WHERE record_id=(SELECT account_id FROM core.accounts WHERE account_number='ACCT-3001')
  AND event_type='BALANCE_UPDATED' ORDER BY event_id;

-- Una asignación sin cambio de balance no debe generar otro evento.
UPDATE core.accounts SET balance=balance
WHERE account_number='ACCT-3001';
SELECT COUNT(*) AS eventos_cdc
FROM audit.universal_cdc_ledger
WHERE record_id=(SELECT account_id FROM core.accounts WHERE account_number='ACCT-3001')
  AND event_type='BALANCE_UPDATED';