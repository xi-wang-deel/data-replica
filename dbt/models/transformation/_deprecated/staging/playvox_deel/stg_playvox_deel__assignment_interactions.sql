-- stg_playvox_deel__assignment_interactions.sql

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
    interaction_user_id,
    evaluation_id,

    -- Strings
    reassigned_from,
    platform,

    -- Numerics

    -- Booleans
    completed,

    -- Dates

    -- Timestamps
    db_updated_at

    -- Semi-structured data

from
    {{ ref('playvox_api__assignment_interactions') }}
