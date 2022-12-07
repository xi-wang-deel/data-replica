{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as termination_reason_id,

    -- Strings
    name as termination_reason,
    type as termination_type,
    frequency

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps

    -- Semi-structured data

from {{ active_snapshot('deel_public__termination_reasons_snapshot') }}
