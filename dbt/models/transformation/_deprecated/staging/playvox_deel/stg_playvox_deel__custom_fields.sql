--stg_playvox_deel__custom_fields.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'custom_field_key',
    enabled = false
) }}

select
    --Primary Key
    custom_field_key,

    -- IDs
    custom_field_id,
    evaluation_id,
    section_id,
    scorecard_id,

    -- Strings
    value,
    type,
    options,
    label,
    platform,

    -- Numerics
    -- Booleans
    is_required,

    -- Dates
    -- Timestamps
    db_updated_at
    -- Semi-structured data

from
    {{ ref('playvox_api__custom_fields') }}
