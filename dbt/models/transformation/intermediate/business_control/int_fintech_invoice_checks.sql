--int_fintech_invoice_checks.sql

{{
  config(
    materialized = 'view',
    schema = 'business_control',
    tags = ['daily', 'business_control'],
) }}

with revenues as (
    select
        invoice_id,
        revenue_stream_id,
        sum(revenue_in_usd) as revenue_in_usd
    from {{ ref('fact_revenues_base') }}
    where revenue_stream_id in (16, 18, 19)
    group by 1, 2
),

refunded_input as (
    select
        root_invoice_id,
        round(sum(child_invoice_exchange_fees), 2) as refunded_exchange_fee
    from {{ ref('refunded_invoices') }}
    where child_invoice_exchange_fees > 0
    group by 1
),

invoice_base as (
    {{ dbt_utils.union_relations([ ref('int_child_invoices'), ref('int_payment_statements') ]) }} --noqa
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
        fi.conversion_rate as fx_rate,
        fi.payment_method,
        fi.fee,
        fi.status,
        coalesce(ri.refunded_exchange_fee, 0) as refunded_exchange_fee,
        fi.currency_rates['rates'][fi.currency] as calculated_rate,
        fi.exchange_fees[fi.payment_currency] as calculated_exchange_fee,
        try_cast(fi.payment_method_fees['fixed']::text as numeric(38, 8)) as providerfixed,
        try_cast(fi.payment_method_fees['variable']::text as numeric(38, 8)) as providervariable,
        fi.amount as amount_in_local_currency,
        fi.amount_usd as amount_usd,
        sum(case
            when r.revenue_stream_id = 16 then r.revenue_in_usd
        end) as payinspread_revenue_in_usd,
        sum(case
            when r.revenue_stream_id = 18 then r.revenue_in_usd
        end) as providerfixed_revenue_in_usd,
        sum(case
            when r.revenue_stream_id = 19 then r.revenue_in_usd
        end) as providervariable_revenue_in_usd
    from invoice_base as fi
        left join revenues as r
            on fi.invoice_id = r.invoice_id
        left join refunded_input as ri
            on fi.invoice_id = ri.root_invoice_id
    group by all
),

child_invoices as (
    select
        parent_invoice_id,
        sum(
            nullif(
                replace(calculated_exchange_fee, 'NaN', 'null'),
                'null'
            )::numeric(38, 8)
        ) as child_exchange_fee_usd,
        sum(refunded_exchange_fee
        ) as refunded_exchange_fee
    from invoice
    where
        currency != payment_currency
        and parent_invoice_id is not null
    group by 1
),

base as (
    select
        {{ dbt_utils.generate_surrogate_key(['parent.analysed_month','parent.invoice_id']) }} as unique_key,
        parent.analysed_month,
        parent.invoice_id as parent_invoice_id,
        parent.currency,
        parent.payment_currency,
        parent.fx_rate as parent_fx_rate,
        parent.calculated_rate as parent_calculated_rate,
        parent.amount_in_local_currency as parent_amount_in_local_currency,
        parent.amount_usd as parent_amount_usd,
        parent.providerfixed / parent_fx_rate as provider_fixed_usd,
        parent.providervariable / parent_fx_rate as provider_variable_usd,
        (child.child_exchange_fee_usd - child.refunded_exchange_fee
        ) as child_exchange_fee_usd,
        (
            iff(parent.calculated_exchange_fee = 'NaN', null, parent.calculated_exchange_fee)
            - parent.refunded_exchange_fee
        ) / parent_fx_rate as parent_exchange_fee_usd,
        parent.payinspread_revenue_in_usd as payinspread_revenue_in_usd,
        parent.providerfixed_revenue_in_usd as providerfixed_revenue_in_usd,
        parent.providervariable_revenue_in_usd as providervariable_revenue_in_usd,
        parent_exchange_fee_usd - coalesce(child_exchange_fee_usd, 0) as payinspread_impact,
        provider_fixed_usd - coalesce(providerfixed_revenue_in_usd, 0) as providerfixed_impact,
        provider_variable_usd - coalesce(providervariable_revenue_in_usd, 0) as providervariable_impact,
        case
            when payinspread_impact > 1 then 'parent exchange fee higher than expected'
            when payinspread_impact < -1 then 'parent exchange fee smaller expected'
            else 'exchange fee inside of expected'
        end as payinspread_flag,
        case
            when providerfixed_impact > 1 then 'provider fixed higher than expected'
            when providerfixed_impact < -1 then 'provider fixed smaller expected'
            else 'provider fixed inside of expected'
        end as providerfixed_flag,
        case
            when providervariable_impact > 1 then 'provider variable higher than expected'
            when providervariable_impact < -1 then 'provider variable smaller expected'
            else 'provider variable inside of expected'
        end as providervariable_flag
    from invoice as parent
        left join child_invoices as child
            on parent.invoice_id = child.parent_invoice_id
    where
        parent.status = 'paid'
        and child.child_exchange_fee_usd is not null
)

select * from base
