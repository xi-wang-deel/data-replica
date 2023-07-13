{{
  config(
    materialized = 'table',
    unique_key = 'employment_id',
    schema = 'product',
    tags = ['hourly']
  )
}}

with employment_cycles as (
    select *
    from {{ ref('int_gp_employment_payroll_events_joined') }}
),

gp_entity_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where experience_type = 'GP'
),

first_cycle as (
    select
        employment_id,
        payroll_event_id,
        cycle_start_date
    from employment_cycles
    where employee_status = 'starter'
),

last_cycle as (
    select
        employment_id,
        payroll_event_id,
        cycle_start_date
    from employment_cycles
    where employee_status = 'leaver'
    qualify rank() over (partition by employment_id order by cycle_start_date asc) = 1
),

employment_cycle_flag as (
    select
        employment_cycles.employment_id,
        employment_cycles.contract_oid,
        employment_cycles.payroll_legal_entity_id,
        employment_cycles.gp_contract_id,
        employment_cycles.payroll_settings_id,
        employment_cycles.client_team_id,
        employment_cycles.employee_number,
        employment_cycles.is_migrated_from_previous_payroll_provider,
        first_cycle.cycle_start_date as starter_cycle_start_date,
        last_cycle.cycle_start_date as leaver_cycle_start_date,
        min(employment_cycles.cycle_start_date) as first_cycle_generated_start_date,
        max(employment_cycles.cycle_start_date) as last_cycle_generated_start_date
    from employment_cycles
    left join last_cycle
        on employment_cycles.employment_id = last_cycle.employment_id
    left join first_cycle
        on employment_cycles.employment_id = first_cycle.employment_id
    {{ dbt_utils.group_by(n=10) }}
),

employment_activity as (
    select
        employment_id,
        contract_oid,
        payroll_legal_entity_id,
        gp_contract_id,
        payroll_settings_id,
        client_team_id,
        employee_number,
        is_migrated_from_previous_payroll_provider,

        starter_cycle_start_date,
        leaver_cycle_start_date,
        first_cycle_generated_start_date,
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


        -- Booleans
        gp_entity_settings.is_payroll_entity_setting_active,
        employment_activity.is_migrated_from_previous_payroll_provider,

        -- Dates
        employment_activity.starter_cycle_start_date,
        employment_activity.leaver_cycle_start_date,
        employment_activity.first_cycle_generated_start_date,
        employment_activity.last_cycle_generated_start_date,
        employment_activity.activity_start_month,
        employment_activity.activity_end_month

    from employment_activity
    left join gp_entity_settings
        on employment_activity.payroll_legal_entity_id = gp_entity_settings.payroll_legal_entity_id
)

select *
from final
