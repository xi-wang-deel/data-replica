{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"],
) }}


select
    r.revenue_date,
    r.revenue_stream_id,
    r.transaction_id,
    r.card_transaction_id,
    r.invoice_id,
    coalesce(fi.parent_invoice_id, r.invoice_id) as parent_invoice_id,
    w.withdrawal_id,
    t.advance_id,
    r.profile_id,
    dr.revenue_stream,
    dr.revenue_category,
    r.currency,
    r.fx_rate,
    sum(r.revenue_in_local_currency) as revenue_local_currency,
    sum(r.revenue_in_usd) as revenue_usd
from
    {{ ref('fact_revenues') }} r
    left join {{ ref('dim_revenue_stream') }} dr
        on dr.revenue_stream_id = r.revenue_stream_id
    left join {{ ref('fact_transactions') }} t
        on r.transaction_id = t.transaction_id
    left join {{ ref('fact_withdrawal') }} w
        on r.transaction_id = w.transaction_id
    left join {{ ref('fact_invoices') }} fi
        on r.invoice_id = fi.invoice_id
group by
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13