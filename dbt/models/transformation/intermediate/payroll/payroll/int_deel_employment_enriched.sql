-- int_deel_employment_enriched.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employment_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with max_min_employment_cycle_dates as (
    select
        epe.employment_id,

        -- First cycle dates
        min(pe.cycle_start_date) as first_cycle_start_date,
        min(case when pe.payroll_event_type = 'REGULAR' then pe.cycle_start_date end) as first_regular_cycle_start_date,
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
        inner join {{ ref('stg_deel_employment__payroll_events') }} as pe
            on epe.payroll_event_id = pe.payroll_event_id
    group by epe.employment_id
),

active_employment_payroll_setting as (
    select
        eps.employment_id,
        eps.payroll_settings_id,
        eps.effective_date as employment_payroll_settings_effective_date,
        ps.has_embedded_payroll_enabled
    from {{ ref('stg_deel_employment__employment_payroll_settings') }} as eps
        inner join {{ ref('stg_deel_employment__payroll_settings') }} as ps
            on eps.payroll_settings_id = ps.payroll_settings_id
    where
        eps.deactivated_at is null
        and ps.is_payroll_entity_setting_active
    qualify row_number() over (partition by eps.employment_id order by eps.effective_date desc) = 1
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
        c.contract_id,
        e.eor_contract_id,
        ee.profile_id,
        ee.first_name || ' ' || ee.last_name as employee_name,
        e.payroll_legal_entity_id,
        le.organization_id as payroll_organization_id,
        aps.payroll_settings_id,
        e.client_team_id,
        e.icp_id,

        -- Strings
        c.contract_type_main,
        e.employment_status,
        e.employee_number,
        e.employment_country,
        e.employment_state,

        -- Numerics
        cpp.registration_lead_time,

        -- Booleans
        e.is_migrated_from_previous_payroll_provider,
        e.is_registered_by_icp,
        aps.has_embedded_payroll_enabled,

        -- Dates
        e.deel_payroll_start_date,
        ecd.first_cycle_start_date,
        ecd.first_cycle_end_date,
        ecd.last_cycle_start_date,
        ecd.last_cycle_end_date,
        ecd.first_regular_cycle_start_date,
        ecd.starter_cycle_start_date,
        ecd.starter_cycle_end_date,
        ecd.leaver_cycle_start_date,
        ecd.leaver_cycle_end_date,
        date_trunc('day', e.registered_by_icp_at) as registered_by_icp_date,
        e.onboarding_due_date,

        -- Timestamps
        aps.employment_payroll_settings_effective_date,
        e.created_at as employment_created_at

    from {{ ref('stg_deel_employment__employments') }} as e
        left join {{ ref('stg_deel_employment__employees') }} as ee
            on e.employee_id = ee.employee_id
        left join {{ ref('stg_deel_employment__country_payroll_policies') }} as cpp
            on e.employment_country = cpp.country
        left join {{ ref('stg_deel_public__contract') }} as c
            on e.contract_oid = c.contract_oid
        left join max_min_employment_cycle_dates as ecd
            on e.employment_id = ecd.employment_id
        left join active_employment_payroll_setting as aps
            on e.employment_id = aps.employment_id
        left join {{ ref('int_legal_entity') }} as le
            on e.payroll_legal_entity_id = le.legal_entity_id
)

select *
from final
