--stg_playvox_deel__assignments.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'workload_key',
    enabled = false
) }}

select
    --Primary Key
    workload_key,

    -- IDs
    workload_assignment_id,
    user_id,
    workload_id,
    site_id,
    ent_id,

    -- Strings
    created_at_readable,
    updated_at_readable,
    status,
    type,
    platform,

    -- Numerics
    workload,
    progress,
    total_expected,
    total_expected_interactions,
    total_assigned,
    total_assigned_interactions,
    goal,
    completed,

    -- Booleans
    -- Dates
    -- Timestamps
    created_at,
    updated_at,
    db_updated_at,

    -- Semi-structured data
    reassigned_from,
    custom_data

from
    {{ ref('playvox_api__assignments') }}
