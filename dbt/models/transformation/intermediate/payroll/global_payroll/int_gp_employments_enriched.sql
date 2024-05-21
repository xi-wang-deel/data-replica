-- int_gp_employments_enriched.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employment_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

-- another int model --> deprecate

with employments as (
    select
        e.employment_id,
        e.employee_id,
        e.email_type,
        e.is_registered_by_icp,
        e.onboarding_due_date,
        e.employment_country,
        e.employment_state,
        cpp.registration_lead_time
    from
        {{ ref('stg_deel_employment__employments') }} as e
        left join {{ ref('stg_deel_employment__country_payroll_policies') }} as cpp
            on e.employment_country = cpp.country
),

employment_cycles as (
    select *
    from {{ ref('int_gp_employment_payroll_events_joined') }}
),

gp_entity_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where
        experience_type = 'GP'
        and is_payroll_entity_setting_active
),

employment_cycle_flag as (
    select
        employment_cycles.employment_id,
        employment_cycles.contract_oid,
        employment_cycles.payroll_legal_entity_id,
        employment_cycles.gp_contract_id,
        employment_cycles.client_team_id,
        employment_cycles.employee_number,
        employments.employee_id,
        employment_cycles.icp_id,
        employment_cycles.is_migrated_from_previous_payroll_provider,
        employments.is_registered_by_icp,
        employments.onboarding_due_date,
        employments.registration_lead_time,
        employments.email_type,
        employments.employment_country,
        employments.employment_state,
        min(employment_cycles.cycle_start_date) as first_cycle_generated_start_date,
        min(case when employment_cycles.is_first_cycle = true then employment_cycles.cycle_end_date end) as first_cycle_generated_end_date,
        max(employment_cycles.cycle_start_date) as last_cycle_generated_start_date,
        min(case when employment_cycles.employee_status = 'leaver' then employment_cycles.cycle_start_date end) as leaver_cycle_start_date,
        min(case when employment_cycles.employee_status = 'starter' then employment_cycles.cycle_start_date end) as starter_cycle_start_date
    from employment_cycles
        left join employments
            on employment_cycles.employment_id = employments.employment_id
    {{ dbt_utils.group_by(n=15) }} --noqa
),

employment_activity as (
    select
        employment_id,
        contract_oid,
        payroll_legal_entity_id,
        gp_contract_id,
        client_team_id,
        icp_id,
        employee_number,
        employee_id,
        is_migrated_from_previous_payroll_provider,
        is_registered_by_icp,
        onboarding_due_date,
        registration_lead_time,
        email_type,
        employment_country,
        employment_state,

        starter_cycle_start_date,
        leaver_cycle_start_date,
        first_cycle_generated_start_date,
        first_cycle_generated_end_date,
        last_cycle_generated_start_date,
        date_trunc(
            'month',
            first_cycle_generated_start_date
        ) as activity_start_month,
        -- termination cycle (leaver) takes precedence in case of severance payment after
        date_trunc(
            'month',
            coalesce(leaver_cycle_start_date, last_cycle_generated_start_date)
        ) as activity_end_month
    from employment_cycle_flag
),

final as (
    select
        -- IDs
        employment_activity.employment_id,
        employment_activity.contract_oid,
        employment_activity.payroll_legal_entity_id,
        employment_activity.gp_contract_id,
        employment_activity.client_team_id,
        employment_activity.icp_id,
        employment_activity.is_registered_by_icp,
        employment_activity.onboarding_due_date,
        employment_activity.registration_lead_time,

        -- Strings
        /* custom logic to reflect gp contract status in reality based on payroll events
           to be replaced by original contract status in contracts table after product fixes the gap */
        case
            when date_trunc('month', current_date()) < employment_activity.activity_start_month
                then 'scheduled'
            when date_trunc('month', current_date()) <= employment_activity.activity_end_month
                then 'in_progress'
            when date_trunc('month', current_date()) > employment_activity.activity_end_month
                then 'completed'
        end as actual_contract_status,
        employment_activity.employee_number,
        employment_activity.employee_id,
        employment_activity.email_type,
        employment_activity.employment_country,
        employment_activity.employment_state,


        -- Booleans
        gp_entity_settings.is_payroll_entity_setting_active,
        employment_activity.is_migrated_from_previous_payroll_provider,

        -- Dates
        employment_activity.starter_cycle_start_date,
        employment_activity.leaver_cycle_start_date,
        employment_activity.first_cycle_generated_start_date,
        employment_activity.first_cycle_generated_end_date,
        employment_activity.last_cycle_generated_start_date,
        employment_activity.activity_start_month,
        employment_activity.activity_end_month

    from employment_activity
        left join gp_entity_settings
            on
                employment_activity.payroll_legal_entity_id = gp_entity_settings.payroll_legal_entity_id
                and
                employment_activity.icp_id = gp_entity_settings.icp_id
)

select *
from final
