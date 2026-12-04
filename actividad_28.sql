-- Actividad 28: flujo registrado por evento y resumen por titular.
CREATE OR REPLACE VIEW analytics.vw_account_recorded_flow AS
SELECT t.transaction_id,t.account_id,t.tx_type,t.amount,t.tx_timestamp,
       core.fn_signed_amount(t.tx_type,t.amount) AS signed_flow,
       SUM(t.amount) OVER(PARTITION BY t.account_id ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS gross_volume_running,
       COUNT(*) OVER(PARTITION BY t.account_id ORDER BY t.tx_timestamp
         RANGE BETWEEN INTERVAL '72 hours' PRECEDING AND CURRENT ROW) AS events_last_72h
FROM core.transactions t;

CREATE OR REPLACE VIEW analytics.vw_customer_recorded_flow AS
WITH account_counts AS (
 SELECT customer_id,COUNT(*) AS account_count FROM core.accounts GROUP BY customer_id
), event_flow AS (
 SELECT a.customer_id,COUNT(t.transaction_id) AS event_count,
        COALESCE(SUM(t.amount),0) AS gross_volume,
        COALESCE(SUM(core.fn_signed_amount(t.tx_type,t.amount)),0) AS net_recorded_flow
 FROM core.accounts a LEFT JOIN core.transactions t USING(account_id)
 GROUP BY a.customer_id
)
SELECT c.customer_id,c.first_name,c.last_name,
       COALESCE(ac.account_count,0) AS account_count,
       COALESCE(ef.event_count,0) AS event_count,
       COALESCE(ef.gross_volume,0) AS gross_volume,
       COALESCE(ef.net_recorded_flow,0) AS net_recorded_flow
FROM core.customers c LEFT JOIN account_counts ac USING(customer_id)
LEFT JOIN event_flow ef USING(customer_id);

SELECT * FROM analytics.vw_account_recorded_flow
ORDER BY account_id,tx_timestamp,transaction_id;
SELECT * FROM analytics.vw_customer_recorded_flow ORDER BY last_name,first_name;

-- Muestra staging aislada: una entrega por clave lógica, con desempate estable.
WITH staging(logical_key,delivery_id,received_at,payload) AS (
 VALUES ('TX-1',1,TIMESTAMPTZ '2026-10-03 10:00+00','primera'),
        ('TX-1',2,TIMESTAMPTZ '2026-10-03 10:01+00','reintento'),
        ('TX-2',3,TIMESTAMPTZ '2026-10-03 10:02+00','otra')
), ranked AS (
 SELECT *,ROW_NUMBER() OVER(PARTITION BY logical_key ORDER BY received_at DESC,delivery_id DESC) AS rn
 FROM staging
)
SELECT logical_key,delivery_id,received_at,payload FROM ranked WHERE rn=1 ORDER BY logical_key;

SELECT * FROM analytics.vw_customer_recorded_flow
WHERE first_name IN ('John','Humberto') ORDER BY first_name;
SELECT a.account_number,COUNT(*) AS eventos_72h
FROM core.transactions t JOIN core.accounts a USING(account_id)
WHERE a.account_number='ACCT-1001'
  AND t.tx_timestamp BETWEEN '2026-09-03 00:00+00'::timestamptz-INTERVAL '72 hours'
                         AND '2026-09-03 23:59:59+00'::timestamptz
GROUP BY a.account_number;