Clave Act. Día 23 — Funciones escalares y procedimientos
seguros
Day 23 Answer
Key — Funciones
escalares y
procedimientos
seguros
Expected Result
La prueba muestra un único evento en la cuenta indicada dentro de la transacción;
al revertir, el estado de la semilla vuelve a los valores previos.


Reference Solution
     CREATE OR REPLACE FUNCTION core.fn_signed_amount(p_type
core.tipo_transaccion,p_amount numeric)
RETURNS numeric LANGUAGE sql IMMUTABLE STRICT AS $$
 SELECT CASE WHEN p_type='DEPOSIT' THEN p_amount ELSE -p_amount END;
$$;
CREATE OR REPLACE PROCEDURE core.prc_record_deposit(p_account_id uuid,p_amount
numeric)
LANGUAGE plpgsql AS $$
BEGIN
 IF p_amount IS NULL OR p_amount<=0 THEN RAISE EXCEPTION 'amount must be
positive'; END IF;
 UPDATE core.accounts SET balance=balance+p_amount,updated_at=CURRENT_TIMESTAMP
 WHERE account_id=p_account_id AND is_active;
 IF NOT FOUND THEN RAISE EXCEPTION 'active account not found'; END IF;
 INSERT INTO core.transactions(account_id,tx_type,amount,description)
 VALUES(p_account_id,'DEPOSIT',p_amount,'Depósito registrado por
procedimiento');
END; $$;
SELECT core.fn_signed_amount('DEPOSIT'::core.tipo_transaccion,25) AS
deposit_flow,
         core.fn_signed_amount('WITHDRAWAL'::core.tipo_transaccion,25) AS
withdrawal_flow;
SELECT balance AS before_balance FROM core.accounts WHERE
account_number='ACCT-1001';
SELECT COUNT(*) AS before_events FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
BEGIN;
CALL core.prc_record_deposit('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',25);
SELECT balance AS trial_balance FROM core.accounts WHERE
account_number='ACCT-1001';
SELECT COUNT(*) AS trial_events FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
ROLLBACK;
SELECT balance AS after_rollback FROM core.accounts WHERE
account_number='ACCT-1001';
SELECT COUNT(*) AS events_after_rollback FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
Lectura de la solución: La aplicación necesita operaciones de depósito y retiro
repetibles bajo un único contrato procedural. El procedimiento debe afectar solo la
cuenta solicitada, registrar un movimiento compatible con el enum y conservar la
integridad cuando el saldo no alcanza. Las pruebas de escritura se realizan dentro
de una transacción que se revierte para no alterar la semilla de los reportes.


Common Valid Variations
Se acepta una actualización condicional con RETURNING o bloqueo explícito de la
fila, si ambas escrituras se realizan de forma atómica y la prueba se revierte.


Common Mistakes
Comprobar saldo y actualizar sin proteger la fila permite carreras; una excepción
posterior a un INSERT parcial no debe dejar un evento confirmado.
Grading Rubric
  ● 35%: Define la función escalar del día sobre un dato numérico sin depender
    de columnas inexistentes. Comprueba su retorno con valores de prueba.
  ● 30%: Crea el procedimiento de depósito sobre core.accounts y
    core.transactions existentes. Valida importe positivo y cuenta identificada;
    registra el evento con tx_type DEPOSIT sin inventar otra tabla core.
  ● 20%: Comprueba el resultado con datos reproducibles: La prueba muestra un
    único evento en la cuenta indicada dentro de la transacción; al revertir, el
    estado de la semilla vuelve a los valores previos.
  ● 15%: Reconoce y evita este error: Comprobar saldo y actualizar sin proteger
    la fila permite carreras; una excepción posterior a un INSERT parcial no debe
    dejar un evento confirmado.
