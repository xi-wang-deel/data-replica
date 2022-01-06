{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- TODO move 0.006 do a separate table with historical values
-- 12
select 
    tr.transaction_id, 
    tr.invoice_id, 
    tr.profile_id,
    tr.team_id,
    tr.created_at,
    tr.currency,
    abs(tr.amount)::float as amount,
    coalesce(r.currency_rates['rates'][tr.currency],1)::numeric(38,8) as fx_rate,
    round((abs(tr.amount)::float / coalesce(r.currency_rates['rates'][tr.currency],1)::numeric(38,8)) * 0.006,2) as amount_usd
from 
    {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
    join {{ date_snapshot('repayments_snapshot', 'repayment_id') }} r 
        on r.repayment_id = tr.repayment_id
    join {{ date_snapshot('advances_snapshot', 'advance_id') }} a 
        on a.advance_id = r.advance_id
where 
    tr.contract_id = -206
    and tr.transaction_type = 'pay_out'