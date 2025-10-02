--rev_miscellaneous_fees.sql
{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

{% set miscellaneous_monthly_fees = ('netx_fee', 'deel_entity_setup_fee', 'office_solution_fee', 'cor_start_delay',
    'ic_start_delay', 'eor_start_delay', 'gp_start_delay', 'system_integrator_fee', 'health_insurance_monthly_subscription_fee',
    'prepaid_billing_expired_credits', 'deel_maintenance_fee', 'eor_single_termination_fee',
    'deel_ats_subscriptions', 'deel_workforce_planning_subscriptions')
    %}

{% set miscellaneous_annual_fees = ('global_hr_dpo_as_a_service_annual_subscription_fee')
    %}

{% set all_miscellaneous_fees = ('netx_fee', 'deel_entity_setup_fee', 'office_solution_fee', 'cor_start_delay',
    'ic_start_delay', 'eor_start_delay', 'gp_start_delay', 'system_integrator_fee', 'health_insurance_monthly_subscription_fee',
    'prepaid_billing_expired_credits', 'deel_maintenance_fee', 'eor_single_termination_fee',
    'deel_ats_subscriptions', 'deel_workforce_planning_subscriptions', 'global_hr_dpo_as_a_service_annual_subscription_fee')
    %}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

dates as (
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
        amount as miscellaneous_fee
    from {{ ref('stg_deel_public__service_reports') }}
    where
        type in {{ all_miscellaneous_fees }}
        and miscellaneous_fee > 0
),

hourly_reports as (
    select
        hourly_report_id as report_id,
        invoice_id,
        type,
        service_period as period_date,
        total as miscellaneous_fee
    from {{ ref('stg_deel_public__hourly_report') }}
    where
        type in ('health_and_safety_training_cost', 'non_statutory_employer_cost')
        and miscellaneous_fee > 0
        --adding manual invoices to avoid missing revenue on H&S
        and (description ilike '%Safety Training%' or description ilike '%Health and Safety Training%' or invoice_id in (19645490, 19645491))
),

invoices as (
    select
        invoice_id,
        invoice_oid,
        parent_invoice_id,
        description as invoice_description,
        contract_id,
        transaction_id,
        profile_id,
        organization_id,
        paid_at,
        updated_at,
        team_id,
        issued_at,
        date_trunc('month', issued_at) as start_month,
        date_trunc('month', issued_at) + interval '11 month' as end_month,
        status,
        currency,
        conversion_rate as fx_rate
    from {{ ref('int_child_invoices') }}
    where
        type in (
            'NETX_FEE',
            'ENTITY_SETUP_SERVICE',
            'OFFICE_SOLUTION_SERVICE',
            'PARTNER',
            'IMPLEMENTATION_DELAY',
            'PAYMENT',
            'PREPAID_BILLING_EXPIRED_CREDITS',
            'GENERIC_ONE_OFF',
            'LEGAL_CONSULTING',
            'DEEL_ATS',
            'DEEL_WORKFORCE_PLANNING'
        )
        and status in ('pending', 'processing', 'paid', 'open')
),



miscellaneous_monthly_fees as (
    select
        service_reports.report_id,
        service_reports.period_date,
        invoices.transaction_id as transaction_id,
        invoices.invoice_id,
        invoices.invoice_oid,
        invoices.parent_invoice_id,
        invoices.invoice_description,
        null as contract_id,
        null as contract_oid,
        null as contract_type,
        null as date_month,
        invoices.profile_id,
        invoices.team_id,
        invoices.organization_id,
        invoices.paid_at,
        invoices.issued_at,
        invoices.status,
        invoices.currency,
        invoices.fx_rate,
        service_reports.type,
        service_reports.miscellaneous_fee
    from
        invoices
        inner join service_reports
            on invoices.invoice_id = service_reports.invoice_id
        left join {{ ref('stg_deel_public__teams') }} as teams
            on invoices.team_id = teams.team_id

    where service_reports.type in {{ miscellaneous_monthly_fees }}

    union all

    select
        hourly_reports.report_id,
        hourly_reports.period_date,
        invoices.transaction_id as transaction_id,
        invoices.invoice_id,
        invoices.invoice_oid,
        invoices.parent_invoice_id,
        invoices.invoice_description,
        invoices.contract_id,
        null as contract_oid,
        null as contract_type,
        null as date_month,
        invoices.profile_id,
        invoices.team_id,
        invoices.organization_id,
        invoices.paid_at,
        invoices.issued_at,
        invoices.status,
        invoices.currency,
        invoices.fx_rate,
        hourly_reports.type,
        hourly_reports.miscellaneous_fee
    from
        invoices
        inner join hourly_reports
            on invoices.invoice_id = hourly_reports.invoice_id
        left join {{ ref('stg_deel_public__teams') }} as teams
            on invoices.team_id = teams.team_id
),

miscellaneous_annual_fees as (
    select
        sr.report_id,
        sr.period_date,
        i.transaction_id as transaction_id,
        i.invoice_id,
        i.invoice_oid,
        i.parent_invoice_id,
        i.invoice_description,
        null as contract_id,
        null as contract_oid,
        null as contract_type,
        dd.date_month,
        i.profile_id,
        i.team_id,
        i.organization_id,
        i.paid_at,
        i.issued_at,
        i.status,
        i.currency,
        c.fx_rate,
        sr.type,
        --monthly amount to be recognized deferred
        div0null(sr.miscellaneous_fee, 12) as miscellaneous_fee
    from
        invoices as i
        inner join service_reports as sr
            on i.invoice_id = sr.invoice_id
        left join {{ ref('stg_deel_public__teams') }} as teams
            on i.team_id = teams.team_id
        left join conversion as c
            on
                i.currency = c.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = c.conversion_date
        inner join dates as dd
            on dd.date_month between coalesce(sr.start_service_month, i.start_month) and coalesce(sr.annual_service_end_month, i.end_month)

    where sr.type = 'global_hr_dpo_as_a_service_annual_subscription_fee'
),

final as (
    select
        mf.report_id,
        mf.transaction_id,
        mf.invoice_id,
        mf.invoice_oid,
        mf.period_date,
        mf.parent_invoice_id,
        case
            when mf.type = 'deel_entity_setup_fee' then 111
            when mf.type = 'netx_fee' then 112
            when mf.type = 'office_solution_fee' then 113
            when mf.type = 'cor_start_delay' then 133
            when mf.type = 'ic_start_delay' then 134
            when mf.type = 'eor_start_delay' then 135
            when mf.type = 'gp_start_delay' then 136
            when mf.type = 'system_integrator_fee' then 131
            when mf.type = 'health_insurance_monthly_subscription_fee' then 139
            when mf.type = 'prepaid_billing_expired_credits' then 146
            when mf.type = 'deel_maintenance_fee' then 150
            when mf.type = 'eor_single_termination_fee' then 172
            when mf.type = 'deel_ats_subscriptions' then 173
            when mf.type = 'deel_workforce_planning_subscriptions' then 174
            when mf.type in ('health_and_safety_training_cost', 'non_statutory_employer_cost') then 183
        end as revenue_stream_id,
        case
            when mf.type in ('cor_start_delay', 'ic_start_delay', 'eor_start_delay', 'gp_start_delay') then mf.period_date
            else mf.issued_at::date
        end as revenue_date,
        case
            when mf.type in ('cor_start_delay', 'ic_start_delay', 'eor_start_delay', 'gp_start_delay') then mf.period_date
            else mf.issued_at
        end as revenue_date_ts,
        mf.contract_id,
        mf.contract_type,
        mf.contract_oid,
        mf.invoice_description,
        mf.profile_id,
        mf.team_id,
        mf.organization_id,
        mf.paid_at,
        mf.issued_at,
        mf.status,
        mf.currency,
        mf.type,
        mf.miscellaneous_fee,
        mf.fx_rate,
        mf.miscellaneous_fee / nullif(mf.fx_rate, 0) as miscellaneous_fee_usd
    from
        miscellaneous_monthly_fees as mf

    union all

    select
        mf.report_id,
        mf.transaction_id,
        mf.invoice_id,
        mf.invoice_oid,
        mf.period_date,
        mf.parent_invoice_id,
        case
            when mf.type = 'global_hr_dpo_as_a_service_annual_subscription_fee' then 55
        end as revenue_stream_id,
        mf.date_month as revenue_date,
        null as revenue_date_ts,
        mf.contract_id,
        mf.contract_type,
        mf.contract_oid,
        mf.invoice_description,
        mf.profile_id,
        mf.team_id,
        mf.organization_id,
        mf.paid_at,
        mf.issued_at,
        mf.status,
        mf.currency,
        mf.type,
        mf.miscellaneous_fee,
        mf.fx_rate,
        mf.miscellaneous_fee / nullif(mf.fx_rate, 0) as miscellaneous_fee_usd
    from
        miscellaneous_annual_fees as mf
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['report_id', 'invoice_id', 'revenue_date']) }} as unique_key
from final
