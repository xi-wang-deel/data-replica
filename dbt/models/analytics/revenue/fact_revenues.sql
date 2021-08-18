{{ config(
    materialized = "table",
    database = "dev_analytics" if target.name == "dev_env" else "analytics",
    schema = "revenue"
) }}

WITH revenue_union AS (
    SELECT transaction_id, revenue_stream as dim_revenue_stream, user_id as dim_client, paid_at, currency, amount, amount_usd
    FROM {{ref('saas_fees')}}
    --UNION ALL
    --SELECT * FROM {{ref('fx_pay_in_spread')}}
)

SELECT *
FROM revenue_union


