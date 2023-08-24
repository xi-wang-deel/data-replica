-- int_gp_employments_enriched.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employment_id',
    schema = 'global_payroll',
    tags = ['hourly']
  )
}}

/*
    CTE with importing data
 */

with employments as (
    select
        e.employment_id,
        e.contract_oid,
        e.payroll_legal_entity_id,
        e.gp_contract_id,
        e.client_team_id,
        e.icp_id,
        e.employee_number,
        e.is_migrated_from_previous_payroll_provider,
        e.is_registered_by_icp,
        e.onboarding_due_date,
        cpp.registration_lead_time
    from
        {{ ref('stg_deel_employment__employments') }} as e
        left join {{ ref('stg_deel_employment__country_payroll_policies') }} as cpp
            on cpp.country = e.employment_country
    where gp_contract_id is not null
),

employment_payroll_events as (
    select
        employment_id,
        employment_payroll_event_id,
        payroll_event_id,
        employee_status
    from {{ ref('stg_deel_employment__employment_payroll_events') }}
),

payroll_events as (
    select
        payroll_event_id,
        cycle_start_date,
        cycle_end_date
    from {{ ref('stg_deel_employment__payroll_events') }}
),

-- employment_cycles as (
--     select *
--     from {{ ref('int_gp_employment_payroll_events_joined') }}
-- ), --DONE

gp_entity_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where experience_type = 'GP'
),

/*
    Middle CTE with some transformations
 */

employment_cycle_flag as (
    select
        employment_payroll_events.employment_id,
        min(payroll_events.cycle_start_date) as first_cycle_generated_start_date,
        max(payroll_events.cycle_start_date) as last_cycle_generated_start_date,
        min(case when employment_payroll_events.employee_status = 'leaver' then payroll_events.cycle_start_date end) as leaver_cycle_start_date,
        min(case when employment_payroll_events.employee_status = 'starter' then payroll_events.cycle_start_date end) as starter_cycle_start_date
    from employment_payroll_events
        left join payroll_events
            on employment_payroll_events.payroll_event_id = payroll_events.payroll_event_id
    {{ dbt_utils.group_by(n=1) }}
),

-- employment_cycle_flag as (
--     select
--         employment_cycles.employment_id,
--         employment_cycles.contract_oid,
--         employment_cycles.payroll_legal_entity_id,
--         employment_cycles.gp_contract_id,
--         employment_cycles.client_team_id,
--         employment_cycles.employee_number,
--         employment_cycles.icp_id,
--         employment_cycles.is_migrated_from_previous_payroll_provider,
--         employments.is_registered_by_icp,
--         employments.onboarding_due_date,
--         employments.registration_lead_time,
--         min(employment_cycles.cycle_start_date) as first_cycle_generated_start_date,
--         max(employment_cycles.cycle_start_date) as last_cycle_generated_start_date,
--         min(case when employment_cycles.employee_status = 'leaver' then employment_cycles.cycle_start_date end) as leaver_cycle_start_date,
--         min(case when employment_cycles.employee_status = 'starter' then employment_cycles.cycle_start_date end) as starter_cycle_start_date
--     from employment_cycles
--         left join employments
--             on employments.employment_id = employment_cycles.employment_id
--     {{ dbt_utils.group_by(n=11) }}
-- ),

-- employment_activity as (
--     select
--         employment_id,
--         contract_oid,
--         payroll_legal_entity_id,
--         gp_contract_id,
--         client_team_id,
--         icp_id,
--         employee_number,
--         is_migrated_from_previous_payroll_provider,
--         is_registered_by_icp,
--         onboarding_due_date,
--         registration_lead_time,
--
--         starter_cycle_start_date,
--         leaver_cycle_start_date,
--         first_cycle_generated_start_date,
--         last_cycle_generated_start_date,
--         first_cycle_generated_start_date as activity_start_date,
--         -- termination cycle (leaver) takes precedence in case of severance payment after
--         coalesce(leaver_cycle_start_date, last_cycle_generated_start_date) as activity_end_date
--     from employment_cycle_flag
-- ),

employment_activity as (
    select
        employment_id,
        first_cycle_generated_start_date,
        last_cycle_generated_start_date,
        leaver_cycle_start_date,
        starter_cycle_start_date,
        first_cycle_generated_start_date as activity_start_date,
        -- termination cycle (leaver) takes precedence in case of severance payment after
        coalesce(leaver_cycle_start_date, last_cycle_generated_start_date) as activity_end_date
    from employment_cycle_flag
),

/*
    Final CTE
 */

final as (
    select
        -- IDs
        employments.employment_id,
        employments.contract_oid,
        employments.payroll_legal_entity_id,
        employments.gp_contract_id,
        employments.client_team_id,
        employments.icp_id,

        -- Strings
        employments.employee_number,
        employments.registration_lead_time,

        /* custom logic to reflect gp contract status in reality based on payroll events
           to be replaced by original contract status in contracts table after product fixes the gap */
        case
            when current_date() < employment_activity.activity_start_date
                then 'scheduled'
            when current_date() <= employment_activity.activity_end_date
                then 'in_progress'
            when current_date() > employment_activity.activity_end_date
                then 'completed'
        end as actual_contract_status,

        -- Booleans
        gp_entity_settings.is_payroll_entity_setting_active,
        employments.is_migrated_from_previous_payroll_provider,
        employments.is_registered_by_icp,

        -- Dates
        employment_activity.starter_cycle_start_date,
        employment_activity.leaver_cycle_start_date,
        employment_activity.first_cycle_generated_start_date,
        employment_activity.last_cycle_generated_start_date,
        employment_activity.activity_start_date,
        employment_activity.activity_end_date,
        employments.onboarding_due_date

from employments
    left join employment_activity
        on employments.employment_id = employment_activity.employment_id
    left join gp_entity_settings
        on employments.payroll_legal_entity_id = gp_entity_settings.payroll_legal_entity_id
        and employments.icp_id = gp_entity_settings.icp_id
)

select *
from final
