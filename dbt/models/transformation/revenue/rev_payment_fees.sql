{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 20
select 
    tr.transaction_id, 
    tr.created_at, 
    tr.profile_id, 
    tr.team_id, 
    inv.invoice_id, 
    inv.paid_at, 
    inv.payment_currency as currency,
    abs(inv.fee) as amount,
    ifNull(inv.currency_rates['rates'][tr.currency], 1)::numeric(38, 8) as fx_rate,
    round(abs(inv.fee) / ifNull(inv.currency_rates['rates'][tr.currency], 1)::numeric(38, 8), 2) as amount_usd
from 
    {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
    join {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv 
        on inv.transaction_id = tr.transaction_id
where 
      inv.status = 'paid'
      and tr.transaction_type = 'pay_in'
      and tr.created_at between '2000-01-01' and '2021-04-22'
      and inv.root_invoice_id is null
      and inv.payment_method is not null