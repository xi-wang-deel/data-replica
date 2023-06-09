{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as payroll_event_id,
    payroll_settings_id,
    reference as payroll_cycle_reference,
    payroll_schedule_id,

    -- Strings
    state,
    action_state,
    type as payroll_event_type,

    -- Numerics

    -- Booleans

    -- Dates
    "START" as cycle_start_date,
    "END" as cycle_end_date,


    -- Timestamps
    "LOCK" as cycle_lock_at,
    created_at,
    updated_at,
    dbt_valid_from,
    dbt_valid_to,
    _fivetran_synced

    -- Semi-structured data

from {{ active_snapshot('deel_employment__payroll_events_snapshot') }}
