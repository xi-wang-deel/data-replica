--stg_playvox_deel__workloads.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'distinct_key_column',
    enabled = false
) }}

select
    --Primary Key
    distinct_key_column,

    -- IDs
    workload_id,
    entity_id,
    ent_id,
    site_id,
    connector_id,

    -- Strings
    name,
    status,
    type,
    entity_type,
    created_by,
    platform,

    -- Numerics
    days,

    -- Booleans
    has_limit,

    -- Dates

    -- Timestamps
    created_at,
    updated_at,
    db_updated_at,

    -- Semi-structured data
    created_by_info,
    schedule,
    pull_data,
    sampling,
    custom_setup,
    bg_process,
    users

from
    {{ ref('playvox_api__workloads') }}
