{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, inv.id invoice_id, inv.paid_at, inv.payment_currency as currency,
    abs(tr.amount) amount,
    coalesce(json_extract_path_text(inv.rates, 'rates.'||tr.currency)::float,1)::float fx_rate,
    json_extract_path_text(inv.rates, 'risks.'||tr.currency)::float fx_risks,
    json_extract_path_text(inv.rates, 'risk')::float fx_risk
  from {{ref('public_transactions')}} tr
  join {{ref('public_invoices')}} inv on inv.id = tr.item_id_int
    where tr.contract_id = -204
    and tr.transaction_type = 'pay_out'
)

select 'earlyPayout' as revenue_stream, transaction_id, created_at, paid_at, amount, currency, user_id, fx_rate, fx_risks, fx_risk, round(amount / fx_rate  * ( 1 + coalesce(fx_risks, fx_risk, 0)),2)  as amount_usd
from v1


/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(created_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.early_pay_out
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'earlyPayout'
    group by 1
    order by 1

Test 2:
select table1.transaction_id, table1.amount_usd
from dev_transformation.dbt_revenue.pay_in_provider_fixed table1
where table1.amount_usd not IN (0)
and table1.transaction_id NOT IN (SELECT table2.internaltransactionid FROM DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES table2)
order by 1
 */