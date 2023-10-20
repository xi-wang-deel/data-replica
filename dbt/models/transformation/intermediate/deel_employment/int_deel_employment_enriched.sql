-- int_deel_employment_enriched.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employment_id',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

/*
    CTE with data imported from other models
 */

with employments as (
    select
        e.employment_id,
        e.contract_oid,
        e.payroll_legal_entity_id,
        e.gp_contract_id,
        e.eor_contract_id,
        e.client_team_id,
        e.icp_id,
        e.employee_number,
        e.is_migrated_from_previous_payroll_provider,
        e.is_registered_by_icp,
        e.onboarding_due_date,
        date_trunc('day', e.registered_by_icp_at) as registered_by_icp_date,
        cpp.registration_lead_time
    from
        {{ ref('stg_deel_employment__employments') }} as e
        left join {{ ref('stg_deel_employment__country_payroll_policies') }} as cpp
            on cpp.country = e.employment_country
    where e.payroll_legal_entity_id not in ('62505', '70764', '68730') --ID of test Entities in PROD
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
        cycle_end_date,
        payroll_event_type
    from {{ ref('stg_deel_employment__payroll_events') }}
),

entity_settings as (
    select
        payroll_legal_entity_id,
        icp_id,
        is_payroll_entity_setting_active
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where experience_type in ('GP', 'EOR', 'PEO')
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
        min(case when employment_payroll_events.employee_status = 'starter' then payroll_events.cycle_start_date end) as starter_cycle_start_date,
        min(
            case
                when
                    payroll_events.payroll_event_type != 'OFFCYCLE'
                    or payroll_events.payroll_event_type is null
                    then payroll_events.cycle_start_date
            end
        ) as first_cycle_generated_start_date_no_offcycle,
        max(
            case
                when
                    payroll_events.payroll_event_type != 'OFFCYCLE'
                    or payroll_events.payroll_event_type is null
                    then payroll_events.cycle_start_date
            end
        ) as last_cycle_generated_start_date_no_offcycle,
        min(
            case
                when (
                    payroll_events.payroll_event_type != 'OFFCYCLE'
                    or payroll_events.payroll_event_type is null
                )
                and employment_payroll_events.employee_status = 'leaver'
                    then payroll_events.cycle_start_date
            end
        ) as leaver_cycle_start_date_no_offcycle
    from employment_payroll_events
        left join payroll_events
            on employment_payroll_events.payroll_event_id = payroll_events.payroll_event_id
    {{ dbt_utils.group_by(n=1) }} -- noqa: PRS
),

employment_activity as (
    select
        employment_id,
        first_cycle_generated_start_date,
        last_cycle_generated_start_date,
        last_cycle_generated_start_date_no_offcycle,
        leaver_cycle_start_date,
        leaver_cycle_start_date_no_offcycle,
        starter_cycle_start_date,
        first_cycle_generated_start_date as payroll_start_date,
        first_cycle_generated_start_date_no_offcycle as payroll_start_date_no_offcycle,
        -- termination cycle (leaver) takes precedence in case of severance payment after
        coalesce(leaver_cycle_start_date, last_cycle_generated_start_date) as payroll_end_date,
        coalesce(leaver_cycle_start_date_no_offcycle, last_cycle_generated_start_date_no_offcycle) as payroll_end_date_no_offcycle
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
        employments.eor_contract_id,
        employments.gp_contract_id,
        employments.client_team_id,
        employments.icp_id,

        -- Strings
        employments.employee_number,
        employments.registration_lead_time,

        /* custom logic to reflect gp contract status in reality based on payroll events
           to be replaced by original contract status in contracts table after product fixes the gap */
        case
            when employments.gp_contract_id is not null and current_date() < employment_activity.payroll_start_date
                then 'scheduled'
            when employments.gp_contract_id is not null and current_date() <= employment_activity.payroll_end_date
                then 'in_progress'
            when employments.gp_contract_id is not null and current_date() > employment_activity.payroll_end_date
                then 'completed'
        end as actual_contract_status,

        -- Booleans
        entity_settings.is_payroll_entity_setting_active,
        employments.is_migrated_from_previous_payroll_provider,
        employments.is_registered_by_icp,

        -- Dates
        employment_activity.starter_cycle_start_date,
        employment_activity.leaver_cycle_start_date,
        employment_activity.first_cycle_generated_start_date,
        employment_activity.last_cycle_generated_start_date,
        employment_activity.payroll_start_date,
        employment_activity.payroll_start_date_no_offcycle,
        employment_activity.payroll_end_date,
        employment_activity.payroll_end_date_no_offcycle,
        employments.registered_by_icp_date,
        employments.onboarding_due_date

    from employments
        left join employment_activity
            on employments.employment_id = employment_activity.employment_id
        left join entity_settings
            on
                employments.payroll_legal_entity_id = entity_settings.payroll_legal_entity_id
                and employments.icp_id = entity_settings.icp_id
)

select *
from final
