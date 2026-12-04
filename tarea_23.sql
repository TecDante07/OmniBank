-- Tarea 23: procedimiento de retiro con actualización condicional y atómica.
CREATE OR REPLACE PROCEDURE core.prc_record_withdrawal(p_account_id uuid,p_amount numeric)
LANGUAGE plpgsql AS $$
DECLARE v_account_id uuid;
BEGIN
 IF p_amount IS NULL OR p_amount<=0 THEN
  RAISE EXCEPTION 'amount must be positive';
 END IF;
 UPDATE core.accounts
 SET balance=balance-p_amount,updated_at=CURRENT_TIMESTAMP
 WHERE account_id=p_account_id AND is_active AND balance>=p_amount
 RETURNING account_id INTO v_account_id;
 IF NOT FOUND THEN
  RAISE EXCEPTION 'account missing, inactive or insufficient funds';
 END IF;
 INSERT INTO core.transactions(account_id,amount,tx_type,description)
 VALUES(v_account_id,p_amount,'WITHDRAWAL','Retiro registrado por procedimiento');
END;
$$;

-- Control negativo: el retiro superior al saldo debe fallar y no modificarlo.
DO $$
DECLARE before_balance numeric; after_balance numeric;
BEGIN
 SELECT balance INTO before_balance FROM core.accounts
 WHERE account_number='ACCT-1001';
 BEGIN
  CALL core.prc_record_withdrawal(
   'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',100000);
  RAISE EXCEPTION 'insufficient-funds call unexpectedly succeeded';
 EXCEPTION WHEN OTHERS THEN
  IF SQLERRM <> 'account missing, inactive or insufficient funds' THEN RAISE; END IF;
 END;
 SELECT balance INTO after_balance FROM core.accounts
 WHERE account_number='ACCT-1001';
 ASSERT after_balance=before_balance,'rejected withdrawal changed balance';
END;
$$;

-- Prueba válida reversible: el importe y el evento solo existen dentro de la transacción.
SELECT balance AS before_trial FROM core.accounts WHERE account_number='ACCT-1001';
SELECT COUNT(*) AS events_before_trial FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
BEGIN;
CALL core.prc_record_withdrawal('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',25);
SELECT balance AS trial_balance FROM core.accounts WHERE account_number='ACCT-1001';
SELECT COUNT(*) AS trial_events FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
ROLLBACK;
SELECT balance AS after_rollback FROM core.accounts WHERE account_number='ACCT-1001';
SELECT COUNT(*) AS events_after_rollback FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
-- El balance esperado de ACCT-1001 permanece en 4950.