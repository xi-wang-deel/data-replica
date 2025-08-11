-- fact_worker_payslips_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_payroll',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('ddd_daily_forex_rates') }}
),

payslips_source as (
    select
        payslips.* exclude (global_payroll_contract_id, peo_contract_id, hris_contract_id, from_date, to_date),
        contracts.contract_id,
        contracts.contract_oid,
        contracts.deel_people_id,
        teams.organization_id,
        contracts.legal_entity_id,
        contracts.group_id,
        contracts.contract_type,
        contracts.contract_category
    from {{ ref('stg_deel_public__payslips') }} as payslips
        left join {{ ref('stg_deel_public__eor_contracts') }} as eorc
            on payslips.eor_contract_id = eorc.eor_contract_id
        left join {{ source('int_ddd_people', 'ddd_int_worker_contracts') }} as contracts
            on
                coalesce(eorc.contract_id, payslips.global_payroll_contract_id, payslips.peo_contract_id, payslips.hris_contract_id)
                = contracts.contract_id
        left join {{ ref('stg_deel_public_stream__teams') }} as teams
            on contracts.group_id = teams.public_id
    where payslips.payslip_deleted_at is null
),

g2n_amount as (
    select
        contract_id,
        payroll_event_external_id,
        sum(net_pay) as net_pay,
        sum(gross_pay) as gross_pay,
        sum(base_salary) as base_salary,
        sum(employer_cost) as employer_cost,
        sum(employer_contribution) as employer_contribution,
        sum(employer_other_liabilities) as employer_other_liabilities
    from {{ ref('ddd_int_g2n_report_items_flattened') }}
    group by all
),

payroll_events as (
    select
        payroll_event_id,
        payroll_calendar_id,
        cycle_start_date,
        cycle_end_date,
        payroll_event_type
    from {{ ref('stg_deel_employment__payroll_events') }}
),

payroll_calendar as (
    select
        payroll_calendar_id,
        pay_date
    from {{ ref('stg_deel_employment__payroll_calendar') }}
),

compensation_currency as (
    select
        contract_oid,
        compensation_currency,
        effective_from,
        effective_to
    from {{ source('int_ddd_people', 'ddd_int_employment_terms_scd') }}
),

organizations as (
    select
        organization_id,
        organization_uuid
    from {{ ref('stg_deel_public__organizations') }}
),

base_data as (
    select
        -- IDs
        payslips.payslip_id,
        payslips.payroll_event_external_id,
        payslips.contract_oid as contract_id,
        payslips.deel_people_id,
        payslips.legal_entity_id,
        payslips.group_id,
        orgs.organization_uuid as organization_id,

        -- Strings
        payslips.contract_type,
        payslips.contract_category,
        payslips.payslip_status,
        payroll_events.payroll_event_type,
        cc.compensation_currency,

        -- Numerics
        round(g2n_amount.net_pay / fx.fx_rate, 2) as net_pay_usd,
        round(g2n_amount.gross_pay / fx.fx_rate, 2) as gross_pay_usd,
        round(g2n_amount.base_salary / fx.fx_rate, 2) as base_salary_usd,
        round(g2n_amount.employer_cost / fx.fx_rate, 2) as employer_cost_usd,
        round(g2n_amount.employer_contribution / fx.fx_rate, 2) as employer_contribution_usd,
        round(g2n_amount.employer_other_liabilities / fx.fx_rate, 2) as employer_other_liabilities_usd,

        -- Dates
        payroll_events.cycle_start_date,
        payroll_events.cycle_end_date,
        payroll_calendar.pay_date::date as pay_date,

        -- Timestamps
        payslips.payslip_created_at,
        payslips.payslip_rejected_at,
        payslips.payslip_uploaded_at,
        payslips.payslip_published_at,
        payslips.payslip_updated_at

    from payslips_source as payslips
        left join g2n_amount
            -- 1 G2N record per contract per cycle for 1 payslip
            on
                payslips.contract_id = g2n_amount.contract_id
                and payslips.payroll_event_external_id = g2n_amount.payroll_event_external_id
        left join payroll_events
            -- N payslip for 1 payroll cycle
            on payslips.payroll_event_external_id = payroll_events.payroll_event_id
        left join payroll_calendar
            on payroll_events.payroll_calendar_id = payroll_calendar.payroll_calendar_id
        left join organizations as orgs
            on payslips.organization_id = orgs.organization_id
        left join compensation_currency as cc
            on
                payslips.contract_oid = cc.contract_oid
                and payroll_events.cycle_end_date >= cc.effective_from::date
                and payroll_events.cycle_end_date <= cc.effective_to::date
        left join conversion as fx
            on
                cc.compensation_currency = fx.to_currency
                and payroll_events.cycle_start_date::date = fx.conversion_date
    where
        payslips.contract_category is not null
),

-- Create ranking for approved payslips by contract
payslip_ranking as (
    select
        *,
        case
            when payslip_status = 'published' then
                row_number() over (
                    partition by contract_id
                    order by pay_date desc, payslip_created_at desc
                )
            else null
        end as approved_payslip_rank
    from base_data
),

final as (
    select
        -- All existing fields
        payslip_id,
        payroll_event_external_id,
        contract_id,
        deel_people_id,
        organization_id,
        legal_entity_id,
        group_id,
        contract_type,
        contract_category,
        payslip_status,
        payroll_event_type,
        compensation_currency,
        net_pay_usd,
        gross_pay_usd,
        base_salary_usd,
        employer_cost_usd,
        employer_contribution_usd,
        employer_other_liabilities_usd,
        cycle_start_date,
        cycle_end_date,
        pay_date,
        payslip_created_at,
        payslip_rejected_at,
        payslip_uploaded_at,
        payslip_published_at,
        payslip_updated_at,

        -- Boolean fields
        case
            when approved_payslip_rank = 1 then true
            else false
        end as is_current_paid_payslip,

        case
            when approved_payslip_rank = 2 then true
            else false
        end as is_previous_paid_payslip

    from payslip_ranking
)

select *
from final