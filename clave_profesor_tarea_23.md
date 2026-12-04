Clave Tar. Día 23 — Extensión de Funciones escalares y
procedimientos seguros



Day 23 Answer
Key — Extensión
de Funciones
escalares y
procedimientos
seguros
Expected Result
El procedimiento queda creado. Una prueba de fondos insuficientes se rechaza y
ACCT-1001 conserva 4950; las pruebas revertidas no alteran la semilla.


Reference Solution
   CREATE OR REPLACE PROCEDURE core.prc_record_withdrawal(p_account_id
uuid,p_amount numeric)
LANGUAGE plpgsql AS $$
BEGIN
 IF p_amount IS NULL OR p_amount<=0 THEN RAISE EXCEPTION 'amount must be
positive'; END IF;
 UPDATE core.accounts SET balance=balance-p_amount,updated_at=CURRENT_TIMESTAMP
 WHERE account_id=p_account_id AND is_active AND balance>=p_amount;
 IF NOT FOUND THEN RAISE EXCEPTION 'account missing, inactive or insufficient
funds'; END IF;
 INSERT INTO core.transactions(account_id,tx_type,amount,description)
 VALUES(p_account_id,'WITHDRAWAL',p_amount,'Retiro registrado por
procedimiento');
END; $$;


-- Prueba aislada del comportamiento esperado.
DO $$
DECLARE before_balance numeric; after_balance numeric;
BEGIN
 SELECT balance INTO before_balance FROM core.accounts WHERE
account_number='ACCT-1001';
 BEGIN
  CALL core.prc_record_withdrawal('aaaaaaaa-aaaa-aaaa-aaaa-
aaaaaaaaaaaa',100000);
  RAISE EXCEPTION 'insufficient-funds call unexpectedly succeeded';
 EXCEPTION WHEN OTHERS THEN
  IF SQLERRM <> 'account missing, inactive or insufficient funds' THEN RAISE;
END IF;
 END;
 SELECT balance INTO after_balance FROM core.accounts WHERE
account_number='ACCT-1001';
 ASSERT after_balance=before_balance, 'rejected withdrawal changed balance';
END $$;
SELECT balance AS before_trial FROM core.accounts WHERE
account_number='ACCT-1001';
SELECT COUNT(*) AS events_before_trial FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
BEGIN;
CALL core.prc_record_withdrawal('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',25);
SELECT balance AS trial_balance FROM core.accounts WHERE
account_number='ACCT-1001';
SELECT COUNT(*) AS trial_events FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
ROLLBACK;
SELECT balance AS after_rollback FROM core.accounts WHERE
account_number='ACCT-1001';
SELECT COUNT(*) AS events_after_rollback FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
Lectura de la solución: El procedimiento de retiro completa la pareja de
operaciones. A diferencia de un depósito, debe comprobar que el saldo alcance
antes de registrar el movimiento. Una prueba de fondos insuficientes debe fallar sin
dejar ni débito parcial ni evento huérfano; otra llamada válida puede probarse con
rollback.


Common Valid Variations
Se acepta una actualización condicional con RETURNING o bloqueo explícito de la
fila, si ambas escrituras se realizan de forma atómica y la prueba se revierte.


Common Mistakes
Comprobar saldo y actualizar sin proteger la fila permite carreras; una excepción
posterior a un INSERT parcial no debe dejar un evento confirmado.


Grading Rubric
   ● 35%: Crea un procedimiento de retiro que reciba cuenta e importe, exija
     amount positivo y bloquee o actualice únicamente la fila objetivo de forma
     coherente con la comprobación de balance.
   ● 30%: Registra un evento WITHDRAWAL solo cuando la operación se acepta.
     Prueba primero un importe superior al saldo y documenta el error esperado y
     la ausencia de cambios.
   ● 20%: Comprueba el resultado con datos reproducibles: El procedimiento
     queda creado. Una prueba de fondos insuficientes se rechaza y ACCT-1001
     conserva 4950; las pruebas revertidas no alteran la semilla.
   ● 15%: Reconoce y evita este error: Comprobar saldo y actualizar sin proteger
     la fila permite carreras; una excepción posterior a un INSERT parcial no debe
     dejar un evento confirmado.
