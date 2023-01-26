{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 7 -215
-- 11 -214
select 
    tr.transaction_id, 
    tr.created_at, 
    inv.profile_id,
    coalesce(tr.team_id, inv.team_id) as team_id,
    inv.invoice_id,
    inv.invoice_oid,
    inv.paid_at, 
    inv.currency,
    abs(inv.amount)::integer as amount_usd,
    case inv.contract_id 
        when -215 then 'dpa_agreement'
        when -214 then 'equipment'
    end as revenue_stream_type
from 
    {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
    join {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv 
        on inv.transaction_id = tr.transaction_id
where 
    (inv.is_paid = true
    or (inv.status = 'processing'
        and inv.paid_at is not null)
    or (inv.processed_at is not null))
    and tr.transaction_type = 'pay_in'
    and inv.payment_method is not null
    and inv.contract_id in (-215, -214)
