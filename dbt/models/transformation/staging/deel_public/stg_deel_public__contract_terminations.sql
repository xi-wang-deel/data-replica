{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as contract_termination_id,
    termination_reason_id,
    initiated_by_profile_id,
    contract_id,

    -- Strings
    initiated_by_side,
    description,
    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    created_at,
    updated_at

    -- Semi-structured data

from {{ active_snapshot('deel_public__contract_terminations_snapshot') }}
