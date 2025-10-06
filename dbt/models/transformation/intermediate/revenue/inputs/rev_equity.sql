-- rev_equity.sql
{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with dates as (
    select distinct date_trunc('month', date) as date_month
    from {{ ref('int_date') }}
),

service_reports as (
    select
        servicereports_id as report_id,
        invoice_id,
        type,
        to_date(period_id || '-01', 'YYYY-MM-DD') as period_date,
        date_trunc('month', period_date)::date as start_service_month,
        date_trunc('month', period_date)::date + interval '11 month' as annual_service_end_month,
        case
            when type = 'equity_annual_subscription_fee'
                then amount / 12
            else amount
        end as equity_monthly_fee_usd  -- monthly amount for semi annual
    from {{ ref('stg_deel_public__service_reports') }}
    where
        type in ('equity_annual_subscription_fee', 'equity_implementation_fee', 'equity_eor_per_head_fee', 'equity_maintenance_fee')
        and status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
),

invoices as (
    select
    --invoice info block
        invoice_id,
        invoice_oid,
        parent_invoice_id,
        description as invoice_description,
        transaction_id,
        profile_id,
        organization_id,
        paid_at,
        team_id,
        issued_at,
        status,
        currency,
        conversion_rate,
        --subscriptions semi annual periods
        date_trunc('month', issued_at) as start_month,
        date_trunc('month', issued_at) + interval '11 month' as end_month --11 months considering the first month is counted in start month
    from {{ ref('int_child_invoices') }}
    where
        status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and contract_id in (-233)
        and type in ('LEGAL_EQUITY')
),

invoice_modelation as (
    select
        dd.date_month as recognition_date,
        sr.report_id,
        inv.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.parent_invoice_id,
        inv.invoice_description,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.status,
        inv.currency, --service reports just works in USD
        inv.conversion_rate,
        sr.type,
        sr.equity_monthly_fee_usd
    from
        invoices as inv
        inner join service_reports as sr
            on inv.invoice_id = sr.invoice_id
        inner join dates as dd
            on dd.date_month between coalesce(sr.start_service_month, inv.start_month) and coalesce(sr.annual_service_end_month, inv.end_month)

    where sr.type = 'equity_annual_subscription_fee'

    union all

    select
        inv.issued_at::date as recognition_date,
        sr.report_id,
        inv.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.parent_invoice_id,
        inv.invoice_description,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.status,
        inv.currency, --service reports just works in USD
        inv.conversion_rate,
        sr.type,
        sr.equity_monthly_fee_usd
    from
        invoices as inv
        inner join service_reports as sr
            on inv.invoice_id = sr.invoice_id

    where sr.type in ('equity_implementation_fee', 'equity_eor_per_head_fee', 'equity_maintenance_fee')
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['inv.recognition_date', 'inv.report_id', 'inv.invoice_id']) }} as unique_key,
        inv.recognition_date,
        inv.report_id,
        inv.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.parent_invoice_id,
        inv.invoice_description,
        null as contract_id,
        null as contract_oid,
        null as contract_type,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.type,
        inv.status,
        inv.currency, --service reports just works in USD
        inv.conversion_rate,
        inv.equity_monthly_fee_usd
    from
        invoice_modelation as inv
        left join {{ ref('stg_deel_public__teams') }} as te
            on
                inv.team_id = te.team_id
                and te.organization_id != 34305
)

select *
from final
