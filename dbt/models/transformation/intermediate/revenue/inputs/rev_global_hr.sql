-- rev_global_hr.sql
{{
  config(
    materialized = 'view',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with dates as (
    select distinct date_trunc('month', date) as date_month
    from {{ ref('int_date') }}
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
            'global_hr_consulting_managed_hr_monthly_subscription_fee',
            'managed_hr_monthly_subscription_fee'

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
        payment_method,
        --subscriptions semi annual periods
        date_trunc('month', issued_at) as start_month,
        date_trunc('month', issued_at) + interval '11 month' as end_month --11 months considering the first month is counted in start month
    from {{ ref('stg_deel_public__invoice') }}
    where
        status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and contract_id in (-233, -256)
        and type in ('LEGAL_CONSULTING', 'MANAGED_HR')
),

invoice_modelation as (
    select
        dd.date_month as revenue_date,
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
        inv.payment_method,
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
        inv.issued_at as revenue_date,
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
        inv.payment_method,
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
            'global_hr_consulting_managed_hr_monthly_subscription_fee',
            'managed_hr_monthly_subscription_fee'
        )
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['inv.invoice_id', 'inv.revenue_date', 'inv.report_id']) }} as unique_key,
        null as line_item_id,
        coalesce(tr.transaction_id, inv.transaction_id) as transaction_id,
        inv.invoice_id,
        null as contract_id, --global_hr has no dedicated contract at this moment
        inv.organization_id,
        case
            when inv.type = 'global_hr_consulting_monthly_subscription_fee' then 48
            when inv.type = 'global_hr_consulting_project_fee' then 84
            when inv.type = 'global_hr_consulting_annual_subscription_fee' then 85
            when inv.type = 'global_hr_consulting_managed_hr_monthly_subscription_fee' then 114
            when inv.type = 'managed_hr_monthly_subscription_fee' then 114
        end as revenue_stream_id,
        inv.profile_id,

        -- Strings
        'USD' as currency, --service reports just works in USD
        null as line_item_type,
        inv.status as invoice_status,
        inv.payment_method,

        -- Numbers
        1 as fx_rate, --service reports just works in USD
        inv.global_hr_monthly_fee_usd as amount_in_local_currency,
        inv.global_hr_monthly_fee_usd as revenue_in_usd,

        -- Timestamps
        inv.revenue_date,
        inv.revenue_date as sales_revenue_date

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
