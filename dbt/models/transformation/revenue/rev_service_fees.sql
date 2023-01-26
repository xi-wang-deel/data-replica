{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 29
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
)

select 
    tr.transaction_id,
    tr.created_at,
    tr.profile_id,
    cs.contract_id,
    ifnull(tr.team_id, inv.team_id) as team_id,
    inv.invoice_id,
    inv.invoice_oid,
    inv.paid_at,
    inv.issued_at,
    tr.currency,
    coalesce(inv.currency_rates['rates'][tr.currency], 1)::numeric(38,8) as inv_rate,
    iff(tr.currency not like 'USD%' and inv_rate = 1, c.fx_rate, inv_rate) as fx_rate,
    round(abs(inv.deel_fee) /
            iff(count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id) = 0,
                1,
                count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id)),8) as deel_fee,
    round(abs(inv.deel_fee /
            coalesce(c.fx_rate, inv_rate)) /
            iff(count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id) = 0,
                1,
               count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id)),8) as amount_usd,
    'v1' as version,
    te.is_deel_shield
from
     {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
    join {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv 
        on tr.transaction_id = inv.transaction_id   -- TODO: #617 Should it be invoice_id?
    left join {{ date_snapshot('teams_snapshot', 'team_id') }} te 
        on ifnull(tr.team_id, inv.team_id) = te.team_id
    left join conversion c
        on tr.currency = c.to_currency
        and inv.paid_at::date = c.conversion_date
    left join {{ date_snapshot('contract_snapshot', 'contract_id') }} cs
        on cs.team_id = te.team_id
        and cs.contract_type not in ('eor', 'employee')
        and ifnull(inv.issued_at, inv.created_at) between cs.effective_date and ifnull(cs.completed_at, '2999-12-12')
where
    tr.transaction_type = 'pay_in'
    and (inv.is_paid = true
        or (inv.status = 'processing' and inv.paid_at is not null)
        or (inv.processed_at is not null))
    and inv.root_invoice_id is null
    and inv.payment_method is not null
    and inv.deel_fee != 0
