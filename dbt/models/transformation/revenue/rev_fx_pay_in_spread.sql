{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 16
with spread as (
  select 
      tr.transaction_id, 
      inv.invoice_id,
      tr.created_at, 
      tr.profile_id, 
      tr.team_id as team_id,  
      inv.paid_at, 
      inv.payment_currency as currency,
      inv.exchange_fee,
      abs(tr.amount) as amount,
      coalesce(inv.currency_rates['rates'][tr.currency], 1)::numeric(38,8) as fx_rate,
      inv.currency_rates['risks'][inv.payment_currency]::numeric(38, 8) as fx_risks,
      inv.currency_rates['risk']::numeric(38, 8) as fx_risk,
      case 
          when inv.created_at < '2020-09-09' and ifnull(inv.exchange_fee, 0) = 0 and inv.currency != inv.payment_currency then 'v1'
          when inv.created_at >= '2020-08-17' and inv.exchange_fee > 0 then 'v2'  
      end as version
  from 
      {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
      join {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv 
          on inv.transaction_id = tr.transaction_id
  where 
      inv.status = 'paid'
      and inv.root_invoice_id is null
)

select 
    transaction_id, 
    invoice_id,
    created_at, 
    profile_id, 
    team_id,  
    paid_at, 
    currency,
    exchange_fee,
    fx_rate,
    fx_risks,
    fx_risk,
    version,
    case version 
        when 'v1' then amount
        when 'v2' then exchange_fee
    end as amount,
    case version 
        when 'v1' then round(amount / fx_rate * (coalesce(fx_risks, fx_risk, 0)), 2) 
        when 'v2' then round(exchange_fee / fx_rate, 2)
    end as amount_usd
from spread
where version is not null
