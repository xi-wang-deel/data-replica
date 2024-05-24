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

-- employment data
with employments as (
    select
        e.employment_id,
        e.contract_oid,
        e.payroll_legal_entity_id,
--         e.gp_contract_id,
        e.eor_contract_id,
        e.client_team_id,
        e.icp_id,
--         e.employee_number,
        e.is_migrated_from_previous_payroll_provider,
        e.is_registered_by_icp,
        e.onboarding_due_date,
        date_trunc('day', e.registered_by_icp_at) as registered_by_icp_date
--         cpp.registration_lead_time
    from
        {{ ref('stg_deel_employment__employments') }} as e
        left join {{ ref('stg_deel_employment__country_payroll_policies') }} as cpp
            on cpp.country = e.employment_country
),

-- employment with payroll events data
employment_payroll_events as (
    select
        employment_id,
        employment_payroll_event_id,
        payroll_event_id,
        employee_status
    from {{ ref('stg_deel_employment__employment_payroll_events') }}
),

-- payroll events data
payroll_events as (
    select
        payroll_event_id,
        cycle_start_date,
        cycle_end_date,
        payroll_event_type
    from {{ ref('int_payroll_events') }}
),

-- entity_settings as (
--     select
--         payroll_legal_entity_id,
--         icp_id,
--         is_payroll_entity_setting_active
--     from {{ ref('stg_deel_employment__payroll_settings') }}
--     where
--         experience_type in ('GP', 'EOR', 'PEO')
--         and is_payroll_entity_setting_active
--
-- ),

/*
    CTEs with transformation
 */

employment_cycle_dates as (
    select
        epe.employment_id,
--         epe.employee_status,
--         epe.payroll_event_id,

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
--         min(
--             case
--                 when
--                     pe.payroll_event_type != 'HISTORICAL'
--                     then payroll_events.cycle_start_date
--             end
--         ) as first_cycle_start_date_no_offcycle,
--         max(
--             case
--                 when
--                     payroll_events.payroll_event_type != 'HISTORICAL'
--                     then payroll_events.cycle_start_date
--             end
--         ) as last_cycle_start_date_no_offcycle,
--         max(
--             case
--                 when
--                     payroll_events.payroll_event_type != 'HISTORICAL'
--                     then payroll_events.cycle_end_date
--             end
--         ) as last_cycle_end_date_no_offcycle,
--         max(
--             case
--                 when (
--                     payroll_events.payroll_event_type != 'HISTORICAL'
--                 )
--                 and employment_payroll_events.employee_status = 'leaver'
--                     then payroll_events.cycle_end_date
--             end
--         ) as leaver_cycle_end_date_no_offcycle
    from employment_payroll_events as epe
        inner join payroll_events as pe
            on epe.payroll_event_id = pe.payroll_event_id
    group by epe.employment_id
),

-- employment_activity as (
--     select
--         employment_id,
--         first_cycle_start_date,
--         first_cycle_start_date_no_offcycle,
--         last_cycle_start_date,
--         last_cycle_start_date_no_offcycle,
--         leaver_cycle_start_date,
--         starter_cycle_start_date,
--         -- termination cycle (leaver) takes precedence in case of severance payment after
--         coalesce(leaver_cycle_end_date_no_offcycle, last_cycle_end_date_no_offcycle) as last_payroll_end_date_no_offcycle
--     from employment_cycle_flag
-- ),

/*
    Final CTE
 */

final as (
    select
        -- IDs
        e.employment_id,
        e.contract_oid,
        e.payroll_legal_entity_id,
        e.eor_contract_id,
--         e.gp_contract_id,
        e.client_team_id,
        e.icp_id,

        -- Strings
--         e.employee_number,
--         e.registration_lead_time,

        -- Booleans
--         'xxxxx'.is_payroll_entity_setting_active,
        e.is_migrated_from_previous_payroll_provider,
        e.is_registered_by_icp,

        -- Dates
        ecd.first_cycle_start_date,
        ecd.first_cycle_end_date,
        -- Last cycle dates
        ecd.last_cycle_start_date,
        ecd.last_cycle_end_date,
        -- Starter cycle dates
        ecd.starter_cycle_start_date,
        ecd.starter_cycle_end_date,
        -- Leaver cycle dates
        ecd.leaver_cycle_start_date,
        ecd.leaver_cycle_end_date,

--         employment_activity.starter_cycle_start_date,
--         employment_activity.leaver_cycle_start_date,
--         employment_activity.first_cycle_start_date,
--         employment_activity.first_cycle_start_date_no_offcycle,
--         employment_activity.last_cycle_start_date,
--         employment_activity.last_cycle_start_date_no_offcycle,
--         employment_activity.last_payroll_end_date_no_offcycle,
        e.registered_by_icp_date,
        e.onboarding_due_date

    from employments as e
        left join employment_cycle_dates as ecd
            on e.employment_id = ecd.employment_id
--         left join entity_settings
--             on
--                 employments.payroll_legal_entity_id = entity_settings.payroll_legal_entity_id
--                 and employments.icp_id = entity_settings.icp_id
)

select *
from final
