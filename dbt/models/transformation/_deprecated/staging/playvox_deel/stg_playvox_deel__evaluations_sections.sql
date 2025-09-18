--stg_playvox_deel__evaluations_sections.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'section_key',
    enabled = false
) }}

select
    --Primary Key
    section_key,

    -- IDs
    section_id,
    evaluation_id,

    -- Strings
    type_fail,
    comment,
    platform,

    -- Numerics
    score,

    -- Booleans
    passed,

    -- Dates
    -- Timestamps
    db_updated_at

    -- Semi-structured data

from
    {{ ref('playvox_api__evaluations_sections') }}
