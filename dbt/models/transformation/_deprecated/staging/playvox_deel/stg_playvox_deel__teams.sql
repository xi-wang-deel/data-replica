--stg_playvox_deel__teams.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'distinct_key_column',
    enabled = false
) }}

-- noqa: disable=L059
select
    --Primary Key
    distinct_key_column,

    -- IDs
    team_id,
    team_leader_id,
    site_id,

    -- Strings
    name,
    description,
    created_by,
    status,
    platform,

    -- Numerics
    total_users,

    -- Booleans
    is_default,

    -- Dates

    -- Timestamps
    created_at_readable,
    updated_at_readable,
    created_at,
    updated_at,
    db_updated_at,

    -- Semi-structured data
    users

from
    {{ ref('playvox_api__teams') }}
