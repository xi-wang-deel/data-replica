-- rev_fx_deel_crypto

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['do_not_run']
) }}
-- do_not_run tag in order to stop refreshing the model (last revenue on April'22), but still using it in fact_revenues_base

-- 15
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

final as (
    select
        tr.transaction_id,
        tr.created_at,
        tr.profile_id,
        tr.invoice_id,
        tr.invoice_oid,
        tr.team_id,
        coalesce(w.paid_at, tr.created_at) as paid_at,
        tr.currency,
        abs(tr.amount)::float * 0.02 as rev_amount,
        coalesce(w.rates['rates'][tr.currency], 1)::numeric(38, 8) as tr_rate,
        c.fx_rate_from_forex,
        iff(tr.currency not like 'USD%' and tr_rate = 1, c.fx_rate_from_forex, tr_rate) as fx_rate,
        round(rev_amount / fx_rate, 2) as amount_usd
    from
        {{ ref('int_transactions') }} as tr
        inner join {{ ref('stg_deel_public__withdrawal') }} as w
            on tr.transaction_id = w.transaction_id
        left join conversion as c
            on
                tr.currency = c.to_currency
                and coalesce(w.paid_at, tr.created_at)::date = c.conversion_date
    where
        w.status = 'paid'
        and tr.created_at between '2000-01-01' and '2021-04-20'
        and tr.transaction_type = 'pay_out'
        and w.payment_method::varchar = 'coinbase'
)

select *
from final
