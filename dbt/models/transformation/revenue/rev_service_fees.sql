{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 29
select 
    tr.transaction_id,
    tr.created_at,
    tr.profile_id,
    ifnull(tr.team_id, inv.team_id) as team_id,
    inv.invoice_id,
    inv.paid_at,
    tr.currency,
    inv.deel_fee,
    coalesce(inv.currency_rates['rates'][tr.currency],1)::numeric(38,8) as fx_rate,
    round(inv.deel_fee / ifNull(inv.currency_rates['rates'][tr.currency], 1)::numeric(38,8), 2) as amount_usd,
    'v1' as version,
    te.is_deel_shield
from 
    {{ active_snapshot('transactions_snapshot') }} tr
    join {{ active_snapshot('invoices_snapshot') }} inv 
        on tr.transaction_id = inv.transaction_id   -- TODO: #617 Should it be invoice_id?
    left join {{ active_snapshot('teams_snapshot') }} te 
        on tr.team_id = te.team_id
where 
    inv.status = 'paid'
    and tr.transaction_type = 'pay_in'
    and inv.root_invoice_id is null
    and inv.payment_method is not null
