{{
  config(
    materialized = 'view',
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with revenues as (
    select
        invoice_id,
        revenue_stream_id,
        sum(revenue_in_usd) as revenue_in_usd
    from {{ ref('fact_revenues') }}
    where revenue_stream_id = 16
    group by 1, 2
),

refunded_input as (
    select
        root_invoice_id,
        round(sum(child_invoice_exchange_fees),2) as refunded_exchange_fee
    from {{ ref('refunded_invoices') }}
    where child_invoice_exchange_fees > 0
    group by 1
),

invoice as (
    select
        date_trunc('month', fi.issued_at)::date as analysed_month,
        fi.invoice_id,
        fi.parent_invoice_id,
        fi.contract_id,
        fi.organization_id,
        fi.currency,
        fi.payment_currency,
        round(fi.fx_rate, 2) as fx_rate,
        fi.payment_method,
        fi.fee,
        fi.status,
        ifnull(ri.refunded_exchange_fee, 0) as refunded_exchange_fee,
        round(fi.currency_rates['rates'][fi.currency], 2) as calculated_rate,
        round(fi.exchange_fees[fi.payment_currency], 2) as exchange_fee_usd,
        round(fi.amount, 2) as amount_in_local_currency,
        round(fi.amount_usd, 2) as amount_usd,
        round(sum(r.revenue_in_usd), 2) as revenue_in_usd
    from analytics.dbt_postgres_rds.fact_invoices as fi
    left join revenues as r
        on r.invoice_id = fi.invoice_id
    left join refunded_input as ri
        on ri.root_invoice_id = fi.invoice_id

  group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16
),

child_invoices as (
    select
        parent_invoice_id,
        sum(nullif(replace(exchange_fee_usd, 'NaN', 'null'), 'null')::numeric(38, 8)) as child_exchange_fee_usd,
        sum(refunded_exchange_fee) as refunded_exchange_fee
    from invoice
    where currency != payment_currency
        and parent_invoice_id is not null
    group by 1
),

base as (
    select
        parent.analysed_month,
        'fxPayinSpread' as revenue_stream,
        parent.invoice_id as parent_invoice_id,
        parent.currency,
        parent.payment_currency,
        parent.fx_rate as parent_fx_rate,
        parent.calculated_rate as parent_calculated_rate,
        parent.amount_in_local_currency as parent_amount_in_local_currency,
        parent.amount_usd as parent_amount_usd,
        child.child_exchange_fee_usd - child.refunded_exchange_fee as child_exchange_fee_usd,
        (nullif(replace(parent.exchange_fee_usd, 'NaN', 'null'), 'null')::numeric(38, 8) - parent.refunded_exchange_fee) as parent_exchange_fee_usd,
        round(sum(parent.revenue_in_usd), 2) as revenue_in_usd,
        parent_exchange_fee_usd - ifnull(revenue_in_usd, 0) as impact,
        case
            when impact > 1 then 'exchange fee higher than expected'
            when impact < -1 then 'exchange fee smaller expected'
        else 'exchange fee inside of expected' end as impact_flags
    from invoice as parent
    left join child_invoices as child
        on child.parent_invoice_id = parent.invoice_id
    where
         parent.status = 'paid'
         and child.child_exchange_fee_usd is not null
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14
)

    select * from base
