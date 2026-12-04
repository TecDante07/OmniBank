Clave Tar. Día 24 — Extensión de Auditoría CDC y guardia
del ledger



Day 24 Answer
Key — Extensión
de Auditoría CDC y
guardia del ledger
Expected Result
Ambos intentos sobre el movimiento se rechazan; su importe 150 permanece. El
ledger conserva el evento de balance del día 24.


Reference Solution
  CREATE OR REPLACE FUNCTION core.fn_guard_transaction_mutation() RETURNS
trigger
LANGUAGE plpgsql AS $$
BEGIN
 RAISE EXCEPTION 'transaction history is append only';
END; $$;
CREATE TRIGGER trg_guard_transaction_mutation
BEFORE UPDATE OR DELETE ON core.transactions
FOR EACH ROW EXECUTE FUNCTION core.fn_guard_transaction_mutation();


-- Prueba aislada del comportamiento esperado.
DO $$
BEGIN
 BEGIN
  UPDATE core.transactions SET amount=amount+1
  WHERE transaction_id='10000000-0000-0000-0000-000000000001';
  RAISE EXCEPTION 'UPDATE unexpectedly succeeded';
 EXCEPTION WHEN OTHERS THEN
  IF SQLERRM <> 'transaction history is append only' THEN RAISE; END IF;
 END;
 BEGIN
  DELETE FROM core.transactions
  WHERE transaction_id='10000000-0000-0000-0000-000000000001';
  RAISE EXCEPTION 'DELETE unexpectedly succeeded';
 EXCEPTION WHEN OTHERS THEN
  IF SQLERRM <> 'transaction history is append only' THEN RAISE; END IF;
 END;
 ASSERT (SELECT amount=150 FROM core.transactions
          WHERE transaction_id='10000000-0000-0000-0000-000000000001'), 'history
changed';
END $$;
SELECT transaction_id,account_id,tx_type,amount
FROM core.transactions
WHERE transaction_id='10000000-0000-0000-0000-000000000001';
SELECT event_id,event_type,recorded_at,payload
FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' ORDER BY event_id;
Lectura de la solución: La política de auditoría debe resistir las dos formas
principales de alterar el historial. La tarea extiende la prueba de la actividad: verifica
UPDATE y DELETE por separado y comprueba que la fila original permanezca
disponible para los reportes analíticos.


Common Valid Variations
Se acepta JSONB con claves adicionales y otro nombre de función si el ledger
mantiene sus columnas públicas y registra exactamente el cambio esperado.


Common Mistakes
Una guardia que solo bloquea UPDATE permite borrar eventos por DELETE;
capturar una excepción sin verificar su mensaje puede ocultar un error distinto. La
fila original y el ledger deben conservarse.


Grading Rubric
   ● 35%: Identifica un movimiento existente de la semilla por transaction_id.
     Intenta cambiar su importe dentro de una prueba controlada y registra la
     excepción emitida por la guardia.
   ● 30%: Intenta eliminar la misma fila y registra también la excepción. Después
     de cada intento consulta importe, tipo y cuenta de la fila original.
   ● 20%: Comprueba el resultado con datos reproducibles: Ambos intentos sobre
     el movimiento se rechazan; su importe 150 permanece. El ledger conserva el
     evento de balance del día 24.
   ● 15%: Reconoce que UPDATE y DELETE deben bloquearse por separado y
     comprueba que la excepción observada procede de la guardia.
