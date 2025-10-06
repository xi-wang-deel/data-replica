SELECT
    financial_account_id,
    TO_DATE(date) AS balance_date,
    TO_DATE(DATE_TRUNC('month', date)) AS balance_month,
    usd_balance
    
FROM analytics.dbt_treasury.fact_last_treasury_balance_per_day
WHERE 1=1
AND financial_account_id IN (2319, 94, 15, 19)
AND balance_date >= '2023-01-01';