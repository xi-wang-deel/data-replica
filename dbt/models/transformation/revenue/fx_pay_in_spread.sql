{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, inv.id invoice_id, inv.paid_at, inv.payment_currency,
    abs(tr.amount) amount,
    coalesce(json_extract_path_text(inv.rates, 'rates.'||inv.payment_currency)::float,1)::float fx_rate,
    json_extract_path_text(inv.rates, 'risks.'||inv.payment_currency)::float fx_risks,
    json_extract_path_text(inv.rates, 'risk')::float fx_risk
  from {{ref('public_transactions')}} tr
  join {{ref('public_invoices')}} inv on inv.internal_tx_id = tr.id
  where inv.created_at >= '1900-01-01' and inv.created_at < '2020-09-09'
    and (inv.exchange_fee IS NULL OR inv.exchange_fee = 0)
    and inv.status = 'paid'
    and inv.root_invoice_id is null
    and inv.currency <> inv.payment_currency
),
v2 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, inv.id invoice_id, inv.paid_at, inv.payment_currency,
    abs(tr.amount) amount,
    inv.exchange_fee,
    coalesce(json_extract_path_text(inv.rates, 'rates.'||inv.payment_currency),1)::float fx_rate
  from {{ref('public_transactions')}} tr
  join {{ref('public_invoices')}} inv on inv.internal_tx_id = tr.id
  where inv.created_at >= '2020-08-17' and inv.created_at <= '9999-01-01'
    and inv.status = 'paid'
    and inv.root_invoice_id is null
    and inv.exchange_fee > 0
)

select 'fxPayinSpread' as revenue_stream, transaction_id, invoice_id, created_at, user_id, paid_at, payment_currency as currency, amount, fx_rate, round(amount / fx_rate * ( coalesce(fx_risks, fx_risk, 0)),2) as amount_usd, 'v1' as version
from v1
union all
select 'fxPayinSpread' as revenue_stream, transaction_id, invoice_id, created_at, user_id, paid_at, payment_currency as currency, exchange_fee, fx_rate, round(exchange_fee / fx_rate ,2) as amount_usd, 'v2' as version
from v2




/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(created_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.fx_pay_in_spread
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'fxPayinSpread'
    group by 1
    order by 1

select table1.transaction_id, table1.amount_usd
    from dev_transformation.dbt_revenue.fx_pay_in_spread table1
    where table1.amount_usd not IN (0)
    and table1.transaction_id NOT IN
                                     (SELECT table2.internaltransactionid FROM DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES table2)
    order by 1
 */