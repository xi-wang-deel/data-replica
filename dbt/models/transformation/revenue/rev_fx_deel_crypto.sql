{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['do_not_run']
) }}
-- do_not_run tag in order to stop refreshing the model (last revenue on April'22), but still using it in fact_revenues_base

-- 15
with conversion as (
    select
        fxt.conversion_date::date as created_at_fx,
        fxt.from_currency,
        fxt.to_currency,
        avg(fxt.rate) as conv_rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
)

select 
    tr.transaction_id, 
    tr.created_at, 
    tr.profile_id,
    tr.invoice_id,
    tr.invoice_oid,
    tr.team_id,
    ifnull(w.paid_at, tr.created_at) as paid_at,
    tr.currency,
    abs(tr.amount)::float * 0.02 as rev_amount,
    ifnull(w.rates['rates'][tr.currency], 1)::numeric(38, 8) as tr_rate,
    iff(tr.currency not like 'USD%' and tr_rate = 1, c.conv_rate, tr_rate) as fx_rate,
    round(rev_amount / fx_rate, 2) as amount_usd
from 
    {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
    join {{ date_snapshot('withdrawal_snapshot', 'withdrawal_id') }} w 
        on w.transaction_id = tr.transaction_id
    left join conversion c
        on tr.currency = c.to_currency
        and ifnull(w.paid_at, tr.created_at)::date = c.created_at_fx
where 
    w.status = 'paid'
    and tr.created_at between '2000-01-01' and '2021-04-20'
    and tr.transaction_type = 'pay_out'
    and w.payment_method::varchar = 'coinbase'
