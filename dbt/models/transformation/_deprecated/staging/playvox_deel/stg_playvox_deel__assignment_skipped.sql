--stg_playvox_deel__assignment_skipped.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'interaction_key',
    enabled = false
) }}

select
    --Primary Key
    interaction_key,

    -- IDs
    interaction_id,
    workload_assignment_id,
    user_id,
    category_id,

    -- Strings
    reason,
    platform,

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    db_updated_at

    -- Semi-structured data

from
    {{ ref('playvox_api__assignment_skipped') }}
