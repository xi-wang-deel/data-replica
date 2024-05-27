-- int_deel_employment_payroll_events_joined.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employment_payroll_event_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

-- employment_payroll_events as SSOT

with employment as (
    select *
    from {{ ref('stg_deel_employment__employments') }}
),

employment_payroll_events as (
    select *
    from {{ ref('stg_deel_employment__employment_payroll_events') }}
),

payroll_events as (
    select *
    from {{ ref('stg_deel_employment__payroll_events') }}
),

payroll_setting as (
    select
        payroll_settings_id,
        experience_type
    from {{ ref('stg_deel_employment__payroll_settings') }}
),

cycle_closed_at as (
    select
        payroll_event_id,
        max(updated_at) as cycle_closed_at
    from payroll_events
    where state = 'CLOSED'
    group by 1
),

final as (
    select
        -- IDs
        employment_payroll_events.employment_payroll_event_id,
        employment_payroll_events.payroll_event_id,
        employment.employment_id,
        employment.contract_oid,
        employment.payroll_legal_entity_id,
--         employment.gp_contract_id,
        employment.client_team_id,
        employment.icp_id,
        payroll_events.payroll_settings_id,

        -- Strings
        payroll_events.payroll_cycle_reference,
        employment_payroll_events.employee_status,
        payroll_events.state as payroll_event_state,
        payroll_events.payroll_event_type,
        ps.experience_type,
        payroll_events.action_state as payroll_event_status,

        -- Booleans
        employment.is_migrated_from_previous_payroll_provider,
        payroll_events.is_created_by_admin,

        -- Dates
        cycle_closed_at.cycle_closed_at,
        payroll_events.cycle_start_date,
        payroll_events.cycle_end_date,
        payroll_events.cycle_lock_at,
        payroll_events.created_at

    from employment_payroll_events
        inner join payroll_events
            on employment_payroll_events.payroll_event_id = payroll_events.payroll_event_id
        inner join payroll_setting as ps
            on payroll_events.payroll_settings_id = ps.payroll_settings_id
        left join employment
            on employment_payroll_events.employment_id = employment.employment_id
        left join cycle_closed_at
            on payroll_events.payroll_event_id = cycle_closed_at.payroll_event_id
)

select *
from final
