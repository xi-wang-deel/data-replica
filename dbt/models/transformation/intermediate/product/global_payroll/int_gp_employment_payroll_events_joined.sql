-- int_gp_employment_payroll_events_joined.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employment_payroll_event_id',
    schema = 'product',
    tags = ['hourly']
  )
}}

/*
    CTE with importing data
 */

with gp_employment as (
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
        payroll_settings_id,
        state as payroll_event_state,
        cycle_start_date,
        cycle_end_date
    from {{ ref('stg_deel_employment__payroll_events') }}
),

gp_entity_settings as (
    select
        payroll_legal_entity_id,
        icp_id,
        is_payroll_entity_setting_active
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where experience_type = 'GP'
),

/*
    Middle CTE with some transformations
 */

employment_cycle_flag as (
    select
        employment_payroll_events.employment_id,
        employment_payroll_events.payroll_event_id,
        min(payroll_events.cycle_start_date) as first_cycle_generated_start_date,
        max(payroll_events.cycle_start_date) as last_cycle_generated_start_date,
        min(case when employment_payroll_events.employee_status = 'leaver' then payroll_events.cycle_start_date end) as leaver_cycle_start_date,
        min(case when employment_payroll_events.employee_status = 'starter' then payroll_events.cycle_start_date end) as starter_cycle_start_date
    from employment_payroll_events
        left join payroll_events
            on employment_payroll_events.payroll_event_id = payroll_events.payroll_event_id
    {{ dbt_utils.group_by(n=2) }}
),

employment_activity as (
    select
        employment_id,
        payroll_event_id,
        first_cycle_generated_start_date,
        last_cycle_generated_start_date,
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
        employment_payroll_events.employment_payroll_event_id,
        gp_employment.employment_id,
        gp_employment.contract_oid,
        employment_payroll_events.payroll_event_id,
        gp_employment.payroll_legal_entity_id,
        gp_employment.gp_contract_id,
        gp_employment.client_team_id,
        gp_employment.icp_id,
        payroll_events.payroll_settings_id,

        -- Strings
        employment_payroll_events.employee_status,
        payroll_events.payroll_event_state,
        gp_employment.employee_number,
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
        gp_employment.is_migrated_from_previous_payroll_provider,
        gp_employment.is_registered_by_icp,
        gp_entity_settings.is_payroll_entity_setting_active,

        -- Dates
        employment_activity.first_cycle_generated_start_date,
        employment_activity.last_cycle_generated_start_date,
        employment_activity.activity_start_date,
        employment_activity.activity_end_date,
        gp_employment.onboarding_due_date,
        gp_employment.registration_lead_time

    from gp_employment
    left join employment_payroll_events
        on gp_employment.employment_id = employment_payroll_events.employment_id
    left join payroll_events
        on employment_payroll_events.payroll_event_id = payroll_events.payroll_event_id
    left join employment_activity
        on gp_employment.employment_id = employment_activity.employment_id
    left join gp_entity_settings
        on gp_employment.payroll_legal_entity_id = gp_entity_settings.payroll_legal_entity_id
        and gp_employment.icp_id = gp_entity_settings.icp_id
)

select *
from final
