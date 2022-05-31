{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"],
) }}


select
    r.revenue_stream_id,
    iff(r.is_card_transaction = false, r.transaction_id, null) as transaction_id,
    iff(r.is_card_transaction = true, r.transaction_id, null) as card_transaction_id,
    r.invoice_id,
    w.withdrawal_id,
    t.advance_id,
    sum(r.revenue_in_usd) as revenue_usd
from
    {{ ref('fact_revenues') }} r
    left join {{ ref('fact_transactions') }} t
        on r.transaction_id = t.transaction_id
        and r.is_card_transaction = false
    left join {{ ref('fact_withdrawal') }} w
        on r.transaction_id = w.transaction_id
        and r.is_card_transaction = false
group by
    1, 2, 3, 4, 5, 6