{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, coalesce(inv.team_id, c.team_id, c2.team_id) team_id, inv.id invoice_id, inv.paid_at, tr.currency,
    inv.deel_fee,
    coalesce(inv.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  join {{ref('public_invoices')}} inv on inv.internal_tx_id = tr.id
  left join {{ref('public_contracts')}} c on c.id = inv.contract_id
  left join {{ref('public_contracts')}} c2 on c2.id = tr.contract_id
  where tr.transaction_type = 'pay_in'
  and inv.root_invoice_id is null
  and inv.payment_method is not null
  and inv.status = 'paid'
)

select 29 as revenue_stream_id, transaction_id, created_at, invoice_id, user_id, team_id, paid_at, currency, deel_fee, fx_rate, round(deel_fee / fx_rate ,2) as amount_usd, 'v1' as version
from v1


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