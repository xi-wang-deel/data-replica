{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "revenue"
  })
}}

--select 'fxPayinSpread' as type, 400 as amount_usd


with v1 as (
  select tr.id transaction_id, tr.created_at,
    tr.amount::float,
    coalesce(json_extract_path_text(inv.rates, 'rates.'||inv.payment_currency),1)::float fx_rate,
    json_extract_path_text(inv.rates, 'risks.'||inv.payment_currency)::float fx_risks,
    json_extract_path_text(inv.rates, 'risk')::float fx_risk
  from {{ref('public_transactions')}} tr
  join {{ref('public_invoices')}} inv on inv.internal_tx_id = tr.id
  where inv.created_at >= '1900-01-01' and inv.created_at < '2020-09-09'
    and (inv.exchange_fee IS NULL OR inv.exchange_fee = 0)
    and inv.status = 'paid'
    and inv.root_invoice_id is null
    and inv.currency <> inv.payment_currency
    and tr.deleted_at IS NULL
),
v2 as (
  select tr.id transaction_id, tr.created_at, inv.exchange_fee,
    coalesce(json_extract_path_text(inv.rates, 'rates.'||tr.payment_currency),1)::float fx_rate
  from {{ref('public_transactions')}} tr
  join {{ref('public_invoices')}} inv on inv.internal_tx_id = tr.id
  where inv.created_at >= '2020-08-17' and inv.created_at <= '9999-01-01'
    and inv.status = 'paid'
    and inv.root_invoice_id is null
    and inv.exchange_fee > 0
    and tr.deleted_at IS NULL
)

select 'fxPayinSpread' as revenue_stream, transaction_id, invoice_id, paid_at, currency, amount, fx_rate, fx_risks, fx_risk, round(amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)),2) as amount_usd, 'v1' as version
from v1
union all
select 'fxPayinSpread' as revenue_stream, transaction_id, invoice_id, paid_at, currency, amount, fx_rate, round(amount / fx_rate * 1 ,2) as amount_usd, 'v2' as version
from v2