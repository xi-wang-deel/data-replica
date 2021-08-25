{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select null transaction_id, inv.id invoice_id, inv.user_id, inv.team_id,
    inv.paid_at, inv.currency, abs(inv.amount) amount,
    coalesce(json_extract_path_text(inv.rates, 'rates.'||inv.currency)::float,1)::float fx_rate,
    json_extract_path_text(inv.rates, 'risks.'||inv.currency)::float fx_risks,
    json_extract_path_text(inv.rates, 'risk')::float fx_risk
  from {{ref('public_invoices')}} inv
  where inv.created_at >= '2019-01-01' and inv.created_at < '2020-08-01'
    and inv.status = 'paid'
    and inv.contract_id IN (-207, -208)
),
v2 as (
  select tr.id transaction_id, inv.id invoice_id, inv.user_id, inv.team_id,
    inv.paid_at, tr.currency, abs(tr.amount) amount,
    coalesce(json_extract_path_text(inv.rates, 'rates.'||tr.currency)::float,1)::float fx_rate,
    json_extract_path_text(inv.rates, 'risks.'||tr.currency)::float fx_risks,
    json_extract_path_text(inv.rates, 'risk')::float fx_risk
  from {{ref('public_transactions')}} tr
  join {{ref('public_invoices')}} inv on inv.id = tr.item_id_int
  where inv.created_at >= '2020-08-01' and inv.created_at <= '9999-01-01'
  and tr.transaction_type = 'pay_out'
  and inv.status = 'paid'
  and inv.contract_id IN (-207, -208)
  and inv.contractor_id = -100
)

select 'saasFees' as revenue_stream, transaction_id, invoice_id, user_id, team_id, paid_at, currency, amount, fx_rate, fx_risks, fx_risk, round(amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)),2) as amount_usd, 'v1' as version
from v1
union all
select 'saasFees' as revenue_stream, transaction_id, invoice_id, user_id, team_id, paid_at, currency, amount, fx_rate, fx_risks, fx_risk, round(amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)),2) as amount_usd, 'v2' as version
from v2



/*
TEST: New VS OLD data: https://docs.google.com/spreadsheets/d/1VSyZBZ6AHQBI5OYT2RpkSY3G3CyV1RfNC1-aQYzf448/edit#gid=0
NEW:
    select to_char(PAID_AT, 'YYYY-MM'), sum(amount_usd)
    from analytics.dbt_revenue.fact_revenues
    where revenue_stream = 'saasFees'
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'saasFees'
    group by 1
    order by 1
 */