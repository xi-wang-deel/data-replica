{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as employment_payroll_event_id,
    employment_id,
    payroll_event_id,

    -- Strings
    created_by,
    lower(employee_status) as employee_status,

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    created_at,
    updated_at,
    dbt_valid_from,
    dbt_valid_to,
    _fivetran_synced

    -- Semi-structured data

from {{ active_snapshot('deel_employment__employment_payroll_events_snapshot') }}
