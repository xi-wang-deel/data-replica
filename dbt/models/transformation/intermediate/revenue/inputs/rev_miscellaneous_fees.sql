--rev_miscellaneous_fees.sql
{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

{% set miscellaneous_fees = ('netx_fee', 'deel_entity_setup_fee', 'office_solution_fee', 'cor_start_delay',
    'ic_start_delay', 'eor_start_delay', 'gp_start_delay', 'system_integrator_fee', 'health_insurance_monthly_subscription_fee',
    'prepaid_billing_expired_credits', 'deel_maintenance_fee', 'eor_single_termination_fee',
    'deel_ats_subscriptions', 'deel_workforce_planning_subscriptions')
    %}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

service_reports as (
    select
        servicereports_id as report_id,
        invoice_id,
        type,
        to_date(period_id || '-01', 'YYYY-MM-DD') as period_date,
        amount as miscellaneous_fee
    from {{ ref('stg_deel_public__service_reports') }}
    where
        type in {{ miscellaneous_fees }}
        and status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and miscellaneous_fee > 0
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
        updated_at,
        team_id,
        issued_at,
        status,
        currency
    from {{ ref('stg_deel_public__invoice') }}
    where
        contract_id in (-246, -233, -245, -261, -258, -260, -229)
        and type in (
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

miscellaneous_fees as (
    select
        service_reports.report_id,
        service_reports.period_date,
        invoices.transaction_id as transaction_id,
        invoices.invoice_id,
        invoices.invoice_oid,
        invoices.root_invoice_id,
        invoices.invoice_description,
        null as contract_id,
        null as contract_oid,
        null as contract_type,
        invoices.profile_id,
        invoices.team_id,
        invoices.organization_id,
        invoices.paid_at,
        invoices.issued_at,
        invoices.status,
        invoices.currency,
        c.fx_rate,
        service_reports.type,
        service_reports.miscellaneous_fee
    from
        invoices
        inner join service_reports
            on service_reports.invoice_id = invoices.invoice_id
        left join {{ ref('stg_deel_public__teams') }} as teams
            on invoices.team_id = teams.team_id
        left join conversion as c
            on
                invoices.currency = c.to_currency
                and coalesce(invoices.paid_at, invoices.updated_at)::date = c.conversion_date
),

final as (
    select
        mf.report_id,
        mf.transaction_id,
        mf.invoice_id,
        mf.invoice_oid,
        mf.period_date,
        mf.root_invoice_id,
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
        end as revenue_stream_id,
        case
            when mf.type in ('cor_start_delay', 'ic_start_delay', 'eor_start_delay', 'gp_start_delay') then mf.period_date
            else mf.issued_at::date
        end as revenue_date,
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
        miscellaneous_fees as mf
)

select *
from final
