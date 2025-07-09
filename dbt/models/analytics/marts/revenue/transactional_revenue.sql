-- transactional_revenue.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue',
    tags = ['hourly', 'revenue'],
) }}

with cards_fee_id as (
    select
        dc.transaction_id,
        dc.card_id
    from
        {{ ref('rev_deel_cards_fee') }} as dc
    group by 1, 2

),

final as (
    select
        r.revenue_key as unique_key,
        r.revenue_date,
        r.revenue_stream_id,
        r.transaction_id,
        r.card_transaction_id,
        coalesce(cf.card_id, fc.card_id) as card_id,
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
        {{ ref('fact_revenues') }} as r
        left join {{ ref('dim_revenue_stream') }} as dr
            on r.revenue_stream_id = dr.revenue_stream_id
        left join {{ ref('fact_transactions') }} as t
            on r.transaction_id = t.transaction_id
        left join {{ ref('fact_withdrawals') }} as w
            on r.transaction_id = w.transaction_id
        left join {{ ref('int_child_invoices') }} as fi
            on r.invoice_id = fi.invoice_id
        left join cards_fee_id as cf
            on r.card_transaction_id = cf.transaction_id
        left join {{ ref('fact_cards') }} as fc
            on r.card_transaction_id = fc.card_transaction_id
    group by all
)

select *
from final
