-- Tarea 22: contar movimientos por cuenta (COUNT devuelve bigint).
CREATE OR REPLACE FUNCTION core.fn_account_tx_count(p_account_id uuid)
RETURNS bigint LANGUAGE plpgsql STABLE AS $$
DECLARE v_count bigint;
BEGIN
 SELECT COUNT(*) INTO v_count FROM core.transactions WHERE account_id=p_account_id;
 RETURN v_count;
END;
$$;

SELECT a.account_number,core.fn_account_tx_count(a.account_id) AS eventos_funcion,
       (SELECT COUNT(*) FROM core.transactions t WHERE t.account_id=a.account_id) AS eventos_directos
FROM core.accounts a WHERE a.account_number IN ('ACCT-3002','ACCT-1001')
ORDER BY a.account_number;
-- Un UUID sin cuenta también devuelve cero: expresa ausencia de eventos, no valida existencia.
SELECT core.fn_account_tx_count('99999999-9999-9999-9999-999999999999'::uuid) AS uuid_desconocido;