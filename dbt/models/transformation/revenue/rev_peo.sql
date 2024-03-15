--rev_peo.sql
{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

service_reports as (
    select
        servicereports_id as report_id,
        invoice_id,
        amount as peo_fee
    from {{ ref('stg_deel_public__service_reports') }}
    where
        type in ('peo_fee')
        or type in ('peo_fee', 'peo_payroll_cost') and description ilike '%Fee%'
        and status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
),

invoices as (
    select
        invoice_id,
        invoice_oid,
        root_invoice_id,
        description as invoice_description,
        transaction_id,
        profile_id,
        organization_id,
        paid_at,
        team_id,
        issued_at,
        status,
        currency_rates
    from {{ ref('stg_deel_public__invoice') }}
    where
        status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and contract_id in (-233, -250)
        and type in ('PEO')
),

peo as (
    select
        service_reports.report_id,
        invoices.transaction_id as transaction_id,
        invoices.invoice_id,
        invoices.invoice_oid,
        invoices.root_invoice_id,
        invoices.invoice_description,
        null as contract_id, --negative contracts for peo invoices
        null as contract_oid,
        null as contract_type,
        invoices.profile_id,
        invoices.team_id,
        invoices.organization_id,
        invoices.paid_at,
        invoices.issued_at,
        invoices.status,
        'USD' as currency, --service reports just works in USD
        1 as fx_rate,
        invoices.currency_rates['risk']::numeric(38, 8) as fx_risk,
        service_reports.peo_fee
    from
        service_reports
        inner join invoices
            on service_reports.invoice_id = invoices.invoice_id
        left join {{ ref('stg_deel_public__teams') }} as teams
            on invoices.team_id = teams.team_id

),

final as (
    select
        peo.report_id,
        peo.transaction_id,
        peo.invoice_id,
        peo.invoice_oid,
        peo.root_invoice_id,
        peo.contract_id,
        peo.contract_type,
        peo.contract_oid,
        peo.invoice_description,
        peo.profile_id,
        peo.team_id,
        peo.organization_id,
        peo.paid_at,
        peo.issued_at,
        peo.status,
        peo.currency,
        'peo' as type,
        peo.peo_fee,
        peo.fx_risk,
        conversion.fx_rate_from_forex,
        iff(peo.currency not like 'USD%' and peo.fx_rate = 1, conversion.fx_rate_from_forex, peo.fx_rate) as fx_rate,
        peo.peo_fee / iff(peo.currency not like 'USD%' and peo.fx_rate = 1, conversion.fx_rate_from_forex, peo.fx_rate) as peo_fee_usd
    from
        peo
        left join conversion
            on
                peo.currency = conversion.to_currency
                and peo.paid_at::date = conversion.conversion_date
)

select *
from final
