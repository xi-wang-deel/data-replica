-- int_eor_payroll_events.sql
{{
  config(
    materialized = 'table',
    unique_key = 'payroll_event_id',
    schema = 'product',
    tags = ['hourly']
  )
}}

with payroll_events as (
    select
        payroll_event_id,
        payroll_settings_id,
        payroll_cycle_reference,
        payroll_schedule_id,
        state,
        action_state,
        payroll_event_type,
        cycle_start_date,
        cycle_end_date,
        cycle_lock_at,
        created_at,
        updated_at
    from {{ ref('stg_deel_employment__payroll_events') }}
),

payroll_settings as (
    select
        payroll_settings_id,
        payroll_legal_entity_id,
        icp_id,
        cycle_type,
        experience_type,
        is_payroll_entity_setting_active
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
        payroll_events.payroll_event_id,
        payroll_events.payroll_settings_id,
        payroll_events.payroll_cycle_reference,
        payroll_events.payroll_schedule_id,
        payroll_settings.payroll_legal_entity_id,
        payroll_settings.icp_id,

        -- Strings
        payroll_events.state,
        payroll_events.action_state,
        payroll_events.payroll_event_type,
        payroll_settings.cycle_type,

        -- Numerics
        -- Booleans
        payroll_settings.is_payroll_entity_setting_active,

        -- Dates
        payroll_events.cycle_start_date,
        payroll_events.cycle_end_date,

        -- Timestamps
        payroll_events.cycle_lock_at,
        payroll_events.created_at,
        cycle_closed_at.cycle_closed_at

    from payroll_events
    left join payroll_settings
        on payroll_events.payroll_settings_id = payroll_settings.payroll_settings_id
    left join cycle_closed_at
        on payroll_events.payroll_event_id = cycle_closed_at.payroll_event_id
    where payroll_settings.experience_type = 'EOR'
)

select *
from final
