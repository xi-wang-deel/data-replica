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

with payroll as (
    select
        events.payroll_event_id,
        settings.payroll_legal_entity_id,
        settings.is_payroll_entity_setting_active,
        events.cycle_start_date,
        events.cycle_end_date,
        events.payroll_event_type,
        settings.experience_type
    from {{ ref('stg_deel_employment__payroll_events') }} events
        inner join {{ ref('stg_deel_employment__payroll_settings') }} settings
            on events.payroll_settings_id = settings.payroll_settings_id
    where settings.experience_type in ('GP', 'EOR', 'PEO')
        and  settings.payroll_legal_entity_id not in ('62505', '70764', '68730') --ID of test Entities in PROD
),

entities as (
    select
        payroll_legal_entity_id,
        experience_type,
        is_payroll_entity_setting_active,
        min(cycle_start_date) as entity_first_cycle_start_date,
        max(cycle_end_date) as entity_last_cycle_end_date
    from payroll
    group by 1, 2, 3
),

employment_payroll_events as (
    select
        employment_id,
        employment_payroll_event_id,
        payroll_event_id,
        employee_status
    from {{ ref('stg_deel_employment__employment_payroll_events') }}
),

employments as (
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
),

/*
    Middle CTE with some transformations
 */

employment_cycle_flag as (
    select
        employment_payroll_events.employment_id,
        min(payroll.cycle_start_date) as first_cycle_start_date,
        max(payroll.cycle_start_date) as last_cycle_start_date,
        min(case when employment_payroll_events.employee_status = 'leaver' then payroll.cycle_start_date end) as leaver_cycle_start_date,
        min(case when employment_payroll_events.employee_status = 'starter' then payroll.cycle_start_date end) as starter_cycle_start_date,
        min(
            case
                when
                    (payroll.payroll_event_type != 'OFFCYCLE'
                        AND payroll.payroll_event_type != 'HISTORICAL'
                    )
                    or payroll.payroll_event_type is null
                    then payroll.cycle_start_date
            end
        ) as first_cycle_start_date_no_offcycle,
        max(
            case
                when
                    (payroll.payroll_event_type != 'OFFCYCLE'
                        AND payroll.payroll_event_type != 'HISTORICAL'
                  )
                    or payroll.payroll_event_type is null
                    then payroll.cycle_start_date
            end
        ) as last_cycle_start_date_no_offcycle,
        max(
            case
                when
                    (payroll.payroll_event_type != 'OFFCYCLE'
                        AND payroll.payroll_event_type != 'HISTORICAL'
                  )
                    or payroll.payroll_event_type is null
                    then payroll.cycle_end_date
            end
        ) as last_cycle_end_date_no_offcycle,
        max(
            case
                when (
                    (payroll.payroll_event_type != 'OFFCYCLE'
                        AND payroll.payroll_event_type != 'HISTORICAL'
                    )
                    or payroll.payroll_event_type is null
                )
                and employment_payroll_events.employee_status = 'leaver'
                    then payroll.cycle_end_date
            end
        ) as leaver_cycle_end_date_no_offcycle
    from employment_payroll_events
        left join payroll
            on employment_payroll_events.payroll_event_id = payroll.payroll_event_id
    {{ dbt_utils.group_by(n=1) }} -- noqa: PRS
),

employment_activity as (
    select
        employment_id,
        first_cycle_start_date,
        first_cycle_start_date_no_offcycle,
        last_cycle_start_date,
        last_cycle_start_date_no_offcycle,
        leaver_cycle_start_date,
        starter_cycle_start_date,
        -- termination cycle (leaver) takes precedence in case of severance payment after
        coalesce(leaver_cycle_end_date_no_offcycle, last_cycle_end_date_no_offcycle) as last_payroll_end_date_no_offcycle
    from employment_cycle_flag
),

/*
    Final CTE
 */

final as (
    select
        -- IDs
        entities.payroll_legal_entity_id,
        employments.employment_id,
        employments.contract_oid,
        employments.eor_contract_id,
        employments.gp_contract_id,
        employments.client_team_id,
        employments.icp_id,

        -- Strings
        employments.employee_number,
        employments.registration_lead_time,
        entities.experience_type,

        -- Booleans
        entities.is_payroll_entity_setting_active,
        employments.is_migrated_from_previous_payroll_provider,
        employments.is_registered_by_icp,

        -- Dates
        entities.entity_first_cycle_start_date,
        entities.entity_last_cycle_end_date,
        employment_activity.starter_cycle_start_date,
        employment_activity.leaver_cycle_start_date,
        employment_activity.first_cycle_start_date,
        employment_activity.first_cycle_start_date_no_offcycle,
        employment_activity.last_cycle_start_date,
        employment_activity.last_cycle_start_date_no_offcycle,
        employment_activity.last_payroll_end_date_no_offcycle,
        employments.registered_by_icp_date,
        employments.onboarding_due_date

    from entities
        left join employments
            on entities.payroll_legal_entity_id = employments.payroll_legal_entity_id
        left join employment_activity
            on employments.employment_id = employment_activity.employment_id
)

select *
from final
