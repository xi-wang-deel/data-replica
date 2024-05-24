-- int_deel_employment_enriched.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employment_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

/*
    CTE referencing models
 */

-- payroll aggregated data for employments with payroll event

with employments as (
    select
        e.employment_id,
        e.employee_id,
        e.employee_number,
        e.email,
        e.contract_oid,
        c.contract_id,
        c.contract_type_main,
        e.employment_status,
        e.deel_payroll_start_date,
        e.payroll_legal_entity_id,
        e.eor_contract_id,
        e.client_team_id,
        e.icp_id,
        e.is_migrated_from_previous_payroll_provider,
        e.is_registered_by_icp,
        e.onboarding_due_date,
        date_trunc('day', e.registered_by_icp_at) as registered_by_icp_date
    from {{ ref('stg_deel_employment__employments') }} as e
        left join {{ ref('stg_deel_employment__country_payroll_policies') }} as cpp
            on cpp.country = e.employment_country
        left join {{ ref('stg_deel_public__contract') }} as c
            on e.contract_oid = c.contract_oid
),

employment_cycle_dates as (
    select
        employment_id,

        -- First cycle dates
        min(pe.cycle_start_date) as first_cycle_start_date,
        min(pe.cycle_end_date) as first_cycle_end_date,
        -- Last cycle dates
        max(pe.cycle_start_date) as last_cycle_start_date,
        max(pe.cycle_end_date) as last_cycle_end_date,
        -- Starter cycle dates
        min(case when epe.employee_status = 'starter' then pe.cycle_start_date end) as starter_cycle_start_date,
        min(case when epe.employee_status = 'starter' then pe.cycle_end_date end) as starter_cycle_end_date,
        -- Leaver cycle dates
        min(case when epe.employee_status = 'leaver' then pe.cycle_start_date end) as leaver_cycle_start_date,
        min(case when epe.employee_status = 'leaver' then pe.cycle_end_date end) as leaver_cycle_end_date

    from {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
        inner join {{ ref('int_payroll_events') }} as pe
            on epe.payroll_event_id = pe.payroll_event_id
    group by epe.employment_id
),

/*
    Final CTE
 */

final as (
    select
        -- IDs
        e.employment_id,
        e.employee_id,
        e.contract_oid,
        e.contract_id,
        e.payroll_legal_entity_id,
        e.eor_contract_id,
        e.client_team_id,
        e.icp_id,

        -- Strings
        e.contract_type_main,
        e.employment_status,
        e.employee_number,
        e.email,

        -- Booleans
        e.is_migrated_from_previous_payroll_provider,
        e.is_registered_by_icp,

        -- Dates
        e.deel_payroll_start_date,
        ecd.first_cycle_start_date,
        ecd.first_cycle_end_date,
        ecd.last_cycle_start_date,
        ecd.last_cycle_end_date,
        ecd.starter_cycle_start_date,
        ecd.starter_cycle_end_date,
        ecd.leaver_cycle_start_date,
        ecd.leaver_cycle_end_date,
        e.registered_by_icp_date,
        e.onboarding_due_date

    from employments as e
        left join employment_cycle_dates as ecd
            on e.employment_id = ecd.employment_id
)

select *
from final
