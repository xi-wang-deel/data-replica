{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue"
) }}

WITH revenue_union AS (
    SELECT transaction_id, invoice_id, revenue_stream as dim_revenue_stream, user_id as dim_client, paid_at, currency, amount as revenue, amount_usd as revenue_in_usd
    FROM {{ref('saas_fees')}}
    --UNION ALL SELECT * FROM {{ref('fx_pay_in_spread')}}
)

SELECT *
FROM revenue_union


