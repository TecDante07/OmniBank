-- Actividad 22: volumen bruto registrado por titular.
CREATE OR REPLACE FUNCTION core.fn_customer_gross(p_customer_id uuid)
RETURNS numeric LANGUAGE plpgsql STABLE AS $$
DECLARE v_total numeric;
BEGIN
 SELECT COALESCE(SUM(t.amount),0)::numeric INTO v_total
 FROM core.accounts a LEFT JOIN core.transactions t USING(account_id)
 WHERE a.customer_id=p_customer_id;
 RETURN COALESCE(v_total,0);
END;
$$;

SELECT c.first_name,c.last_name,core.fn_customer_gross(c.customer_id) AS gross_volume
FROM core.customers c WHERE c.first_name IN ('John','Humberto') ORDER BY c.first_name;
SELECT c.first_name,c.last_name,COALESCE(SUM(t.amount),0) AS gross_volume_directo
FROM core.customers c LEFT JOIN core.accounts a USING(customer_id)
LEFT JOIN core.transactions t USING(account_id)
WHERE c.first_name IN ('John','Humberto')
GROUP BY c.customer_id,c.first_name,c.last_name ORDER BY c.first_name;