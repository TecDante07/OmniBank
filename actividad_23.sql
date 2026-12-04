-- Actividad 23: flujo con signo y procedimiento atómico de depósito.
CREATE OR REPLACE FUNCTION core.fn_signed_amount(p_type core.tipo_transaccion,p_amount numeric)
RETURNS numeric LANGUAGE sql IMMUTABLE STRICT
AS $$ SELECT CASE WHEN p_type='DEPOSIT' THEN p_amount ELSE -p_amount END $$;

CREATE OR REPLACE PROCEDURE core.prc_record_deposit(p_account_id uuid,p_amount numeric)
LANGUAGE plpgsql AS $$
DECLARE v_account_id uuid;
BEGIN
 IF p_amount IS NULL OR p_amount<=0 THEN RAISE EXCEPTION 'El importe del depósito debe ser positivo'; END IF;
 UPDATE core.accounts SET balance=balance+p_amount,updated_at=CURRENT_TIMESTAMP
 WHERE account_id=p_account_id AND is_active RETURNING account_id INTO v_account_id;
 IF NOT FOUND THEN RAISE EXCEPTION 'La cuenta no existe o no está activa'; END IF;
 INSERT INTO core.transactions(account_id,amount,tx_type,description)
 VALUES(v_account_id,p_amount,'DEPOSIT','Depósito registrado por procedimiento');
END;
$$;

SELECT core.fn_signed_amount('DEPOSIT',25) AS deposito_firmado,
       core.fn_signed_amount('WITHDRAWAL',5) AS retiro_firmado,
       core.fn_signed_amount('TRANSFER',10) AS transferencia_firmada;

BEGIN;
CALL core.prc_record_deposit((SELECT account_id FROM core.accounts WHERE account_number='ACCT-1001'),25);
SELECT account_number,balance FROM core.accounts WHERE account_number='ACCT-1001';
SELECT t.transaction_id,t.amount,t.tx_type FROM core.transactions t
JOIN core.accounts a USING(account_id) WHERE a.account_number='ACCT-1001'
ORDER BY t.tx_timestamp DESC,t.transaction_id DESC LIMIT 1;
ROLLBACK;
SELECT account_number,balance FROM core.accounts WHERE account_number='ACCT-1001';