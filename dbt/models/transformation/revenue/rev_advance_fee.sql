{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}


select 
    tr.transaction_id,
    tr.created_at, 
    tr.invoice_id,
    tr.profile_id, 
    tr.team_id,
    a.approved_at as paid_at, 
    tr.currency,
    abs(a.discount_amount) as amount_usd
from 
    {{ active_snapshot('transactions_snapshot') }} tr
    join {{ active_snapshot('advances_snapshot') }} a 
        on a.advance_id = tr.advance_id
where 
    tr.contract_id = -210
    and tr.transaction_type = 'pay_in'