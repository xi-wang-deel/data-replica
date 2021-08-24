{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, inv.id invoice_id, inv.paid_at, inv.payment_currency,
    abs(tr.amount) amount,
    coalesce(json_extract_path_text(inv.rates, 'rates.'||inv.payment_currency),1)::float fx_rate,
    json_extract_path_text(inv.payment_method_fees, 'variable')::float providerVariable
  from {{ref('public_transactions')}} tr
  join {{ref('public_invoices')}} inv on inv.internal_tx_id = tr.id
    where inv.status = 'paid'
    and inv.root_invoice_id is null
    and inv.payment_method_fees is not null
)

select 'payinProviderVariable' as revenue_stream, transaction_id, created_at, amount, payment_currency, user_id, fx_rate,round(providerVariable / fx_rate ,2) as amount_usd
from v1
where providerVariable IS NOT NULL



/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(created_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.pay_in_provider_variable
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'payinProviderVariable'
    group by 1
    order by 1

Test 2:
select table1.transaction_id, table1.amount_usd
from dev_transformation.dbt_revenue.pay_in_provider_fixed table1
where table1.amount_usd not IN (0)
and table1.transaction_id NOT IN (SELECT table2.internaltransactionid FROM DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES table2)
order by 1
 */