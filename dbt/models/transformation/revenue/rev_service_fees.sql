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
    tr.team_id,
    inv.invoice_id,
    inv.paid_at,
    tr.currency,
    inv.deel_fee,
    coalesce(inv.currency_rates['rates'][tr.currency],1)::numeric(38,8) as fx_rate,
    round(inv.deel_fee / ifNull(inv.currency_rates['rates'][tr.currency], 1)::numeric(38,8), 2) as amount_usd,
    'v1' as version,
    te.name as team_name,
    te.is_deel_shield,
    {{ dbt_greatest(['tr.dbt_valid_from', 'inv.dbt_valid_from', 'te.dbt_valid_from']) }} as valid_from,
    {{ stop_date([{'tr':true}, {'inv':true}, {'te':false}]) }} as stop_date
from 
    {{ ref('transactions_snapshot') }} tr
    join {{ref('invoices_snapshot')}} inv 
        on tr.transaction_id = inv.transaction_id
        and {{ join_snapshots('tr', 'inv') }}
    left join {{ ref('teams_snapshot') }} te 
        on te.team_id = tr.team_id
        and {{ join_snapshots('te', 'tr') }}
where 
    inv.status = 'paid'
    and tr.transaction_type = 'pay_in'
    and inv.root_invoice_id is null
    and inv.payment_method is not null


/*
TEST: New VS OLD data: https://docs.google.com/spreadsheets/d/1VSyZBZ6AHQBI5OYT2RpkSY3G3CyV1RfNC1-aQYzf448/edit#gid=0
NEW:
    select to_char(PAID_AT, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.service_fees
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'serviceFees'
    group by 1
    order by 1;


Test 2:

 */