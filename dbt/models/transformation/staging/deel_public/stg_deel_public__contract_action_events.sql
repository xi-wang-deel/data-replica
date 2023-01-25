{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id                          as event_id,
    initiated_by_profile_id,
    contract_id,
    team_id,

    -- Strings
    type                        as event_type,
    reason                      as event_action,
    ip,
    profile_name,

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    created_at,

    -- Semi-structured data
    data

from {{ source('deel_public', 'contract_action_events') }}

