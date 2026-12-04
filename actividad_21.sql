-- Actividad 21: vista actual por cuenta y vista materializada por cuenta-mes.
CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT a.account_id,a.account_number,c.email,
       COUNT(t.transaction_id) AS tx_count,
       COALESCE(SUM(t.amount),0) AS gross_volume
FROM core.accounts a
JOIN core.customers c USING(customer_id)
LEFT JOIN core.transactions t USING(account_id)
GROUP BY a.account_id,a.account_number,c.email;

CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_monthly_account_volume AS
SELECT account_id,date_trunc('month',tx_timestamp)::date AS month,
       COUNT(*) AS tx_count,SUM(amount) AS gross_volume
FROM core.transactions
GROUP BY account_id,date_trunc('month',tx_timestamp)::date
WITH DATA;

CREATE UNIQUE INDEX IF NOT EXISTS uq_mv_monthly_account_volume
ON analytics.mv_monthly_account_volume(account_id,month);

-- La vista normal conserva las cinco cuentas, incluso las que no tienen eventos.
SELECT account_id,account_number,email,tx_count,gross_volume
FROM analytics.vw_customer_activity ORDER BY account_number;

-- Cinco grupos cuenta-mes: tres de septiembre y dos de octubre.
SELECT account_id,month,tx_count,gross_volume
FROM analytics.mv_monthly_account_volume ORDER BY account_id,month;
SELECT COUNT(*) AS account_count FROM analytics.vw_customer_activity;
SELECT COUNT(*) AS account_month_groups FROM analytics.mv_monthly_account_volume;