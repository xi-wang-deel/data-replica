-- int_payroll_events

{{
  config(
    materialized = 'table',
    unique_key = 'payroll_event_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with payroll_events as (
    select *
    from {{ ref('stg_deel_employment__payroll_events') }}
),

payroll_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where payroll_legal_entity_id not in ('70764', '86756', '85357', '84304', '84073', '79350', '73600') -- all from organization Embedded Payroll Test
),

final as (
    select
        -- IDs
        payroll_events.payroll_event_id,
        payroll_events.payroll_settings_id,
        payroll_events.payroll_cycle_reference,
        payroll_events.payroll_schedule_id,
        payroll_events.payroll_calendar_id,
        payroll_settings.payroll_legal_entity_id,
        payroll_settings.icp_id,

        -- Strings
        payroll_events.state,
        payroll_events.action_state,
        payroll_settings.cycle_type,
        payroll_events.payroll_event_type,
        payroll_settings.experience_type,

        -- Numerics
        -- Booleans
        payroll_settings.is_payroll_entity_setting_active,
        payroll_settings.is_soft_gp_enabled,
        payroll_settings.has_embedded_payroll_enabled,

        -- Dates
        payroll_events.cycle_start_date,
        payroll_events.cycle_end_date,

        -- Timestamps
        payroll_events.cycle_lock_at,
        payroll_events.created_at as payroll_event_created_at,
        payroll_settings.deactivated_at as payroll_setting_deactivated_at

    from payroll_events
        inner join payroll_settings
            on payroll_events.payroll_settings_id = payroll_settings.payroll_settings_id
)

select *
from final
