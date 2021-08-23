{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

--select 'fxPayoutSpread' as type, 1800 as amount_usd


with v1 as (
  select tr.id transaction_id, tr.created_at, abs(tr.amount) amount,
    coalesce(json_extract_path_text(w.rates, 'rates.'||tr.currency),1)::float fx_wrate,
    json_extract_path_text(p.fees, 'exchangeVariable')::float exchangeVariable
  from {{ref('public_transactions')}} tr
  join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  join {{ref('payments_payment')}} p on p.client_ref = CAST(tr.id AS TEXT)
  where tr.transaction_type = 'pay_out'
    and w.status = 'paid'
    --and tr.deleted_at IS NULL
)

select 'payoutExchangeVariable' as revenue_stream, transaction_id, created_at, fx_wrate,round(exchangeVariable / fx_wrate ,2) as amount_usd
from v1
where exchangeVariable IS NOT NULL


/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(created_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.pay_out_exchange_variable
    where revenue_stream = 'payoutExchangeVariable'
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'payoutExchangeVariable'
    group by 1
    order by 1
 */