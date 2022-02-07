{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 15
select 
    tr.transaction_id, 
    tr.created_at, 
    tr.profile_id,
    tr.invoice_id,
    tr.team_id,
    ifnull(w.paid_at, tr.created_at) as paid_at,
    tr.currency,
    abs(tr.amount)::float * 0.02 as rev_amount,
    ifnull(w.rates['rates'][tr.currency], 1)::numeric(38, 8) as fx_rate,
    round(rev_amount / fx_rate, 2) as amount_usd
from 
    {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
    join {{ date_snapshot('withdrawal_snapshot', 'withdrawal_id') }} w 
        on w.transaction_id = tr.transaction_id
where 
    w.status = 'paid'
    and tr.created_at between '2000-01-01' and '2021-04-20'
    and tr.transaction_type = 'pay_out'
    and w.payment_method::varchar = 'coinbase'
