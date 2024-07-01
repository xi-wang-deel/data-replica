-- rev_global_hr.sql
{{
  config(
    materialized = 'view',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with dates as (
    select distinct date_trunc('month', date) as date_month
    from {{ ref('dim_date') }}
),

transactions as (
    select
        transaction_id,
        currency,
        transaction_type,
        item_id
    from {{ ref('stg_deel_public__transactions') }}
    where
        transaction_type = 'pay_out'
        or transaction_type is null
),

service_reports as (
    select
        servicereports_id as report_id,
        invoice_id,
        type,
        case
            when type = 'global_hr_consulting_annual_subscription_fee'
                then amount / 12
            else amount
        end as global_hr_monthly_fee_usd  -- monthly amount for semi annual
    from {{ ref('stg_deel_public__service_reports') }}
    where
        type in (
            'global_hr_consulting_project_fee',
            'global_hr_consulting_annual_subscription_fee',
            'global_hr_consulting_monthly_subscription_fee',
            'global_hr_consulting_managed_hr_monthly_subscription_fee'
        )
        and status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
),

invoices as (
    select
    --invoice info block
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
        currency_rates,
        --subscriptions semi annual periods
        date_trunc('month', issued_at) as start_month,
        date_trunc('month', issued_at) + interval '11 month' as end_month --11 months considering the first month is counted in start month
    from {{ ref('stg_deel_public__invoice') }}
    where
        status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and contract_id in (-233)
        and type in ('LEGAL_CONSULTING')
),

invoice_modelation as (
    select
        dd.date_month as recognition_date,
        sr.report_id,
        inv.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.invoice_description,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.status,
        'USD' as currency, --service reports just works in USD
        inv.currency_rates,
        sr.type,
        sr.global_hr_monthly_fee_usd
    from
        invoices as inv
        inner join service_reports as sr
            on inv.invoice_id = sr.invoice_id
        inner join dates as dd
            on dd.date_month between inv.start_month and inv.end_month

    where sr.type = 'global_hr_consulting_annual_subscription_fee'

    union all

    select
        inv.issued_at as recognition_date,
        sr.report_id,
        inv.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.invoice_description,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.status,
        'USD' as currency, --service reports just works in USD
        inv.currency_rates,
        sr.type,
        sr.global_hr_monthly_fee_usd
    from
        invoices as inv
        inner join service_reports as sr
            on inv.invoice_id = sr.invoice_id

    where
        sr.type in (
            'global_hr_consulting_project_fee',
            'global_hr_consulting_monthly_subscription_fee',
            'global_hr_consulting_managed_hr_monthly_subscription_fee'
        )
),

final as (
    select
        inv.recognition_date,
        inv.report_id,
        coalesce(tr.transaction_id, inv.transaction_id) as transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.invoice_description,
        null as contract_id, --global_hr has no dedicated contract at this moment
        null as contract_oid,
        null as contract_type,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.type,
        inv.status,
        'USD' as currency, --service reports just works in USD
        coalesce(inv.currency_rates['rates'][tr.currency], 1)::numeric(38, 8) as rate,
        inv.currency_rates['risks'][tr.currency]::numeric(38, 8) as fx_risks,
        inv.currency_rates['risk']::numeric(38, 8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate,
        inv.global_hr_monthly_fee_usd
    from
        invoice_modelation as inv
        left join transactions as tr
            on try_to_number(tr.item_id) = inv.invoice_id
        left join {{ ref('stg_deel_public__teams') }} as te
            on
                inv.team_id = te.team_id
                and te.organization_id != 34305
)

select *
from final
