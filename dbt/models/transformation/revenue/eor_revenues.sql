{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with eor_invoices as (
  select inv.id , inv.status, inv.internal_tx_id, COALESCE(parent_invoice.issued_at, inv.issued_at) as created_at, inv.currency as contract_currency,
    inv.user_id, COALESCE(eor.management_comission, 0) as management_comission, inv.rates,
    parent_invoice.id as reactivated_invoice_id,
    SUM( CASE
        when hr.type = 'management_fee' then hr.total
        else 0
        end) as management_fee,
    sum(COALESCE(hr.deel_commission, 0)) as adjustments
  from {{ref('public_invoices')}} inv
  inner join {{ref('public_contracts')}} c on inv.contract_id = c.id and c.contract_type = 'eor'
  inner join {{ref('public_eorcontracts')}} eor_c on eor_c.contract_id = c.id
  inner join {{ref('public_eors')}} eor on eor_c.eor_id = eor.id
  left join {{ref('public_hourly_report')}} hr on hr.invoice_id = inv.id
  left join {{ref('public_invoices')}} parent_invoice on parent_invoice.reactivated_id = inv.id
  --left join {{ref('forex_transactions')}} fxt on fxt.created_at = inv.created_at
    where inv.status IN ('pending','preprocessing','processing','paid','open')
    and inv.type <> 'EOR_DEPOSIT'
    --AND COALESCE(parent_invoice.issued_at, i.issued_at) >= ${filter.fromDate}
    -- AND COALESCE(parent_invoice.issued_at, i.issued_at) < ${filter.toDate}
    GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9
),

 eor_2 as (
           select 'eorRevenues' as revenue_stream, internal_tx_id as transaction_id, contract_currency, created_at,
           user_id, rates,
           OBJECT_CONSTRUCT('invoiceId', id, 'status', status, 'reactivatedInvoiceId', reactivated_invoice_id) as payload,
           (management_fee * management_comission + adjustments) as mgmt,
           coalesce(rates['rates'][contract_currency],1)::numeric(38,8) as fx_rate,
           rates['risks'][contract_currency]::numeric(38,8) as fx_risks,
           rates['risk']::numeric(38,8) as fx_risk
        /*   CASE when rates is null then null
        else
       ((management_fee * management_comission + adjustments)/
        coalesce(rates['rates'][contract_currency],1)::numeric(38,8) * ( 1 +
        coalesce((rates['risks'][contract_currency],1)::numeric(38,8), (rates['risk'])::numeric(38,8),0 )))
        end
        as amount_usd*/
from eor_invoices
    )

select *,
        CASE when rates is null then null
        else
       ( mgmt/ fx_rate * ( 1 + coalesce(fx_risks, fx_risk,0 )))
        end
        as amount_usd
from eor_2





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