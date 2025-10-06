--stg_playvox_deel__scorecards_sections.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'scorecard_section_key',
    enabled = false
) }}

select
    --Primary Key
    scorecard_section_key,

    -- IDs
    section_id,
    scorecard_id,

    -- Strings
    type,
    name,
    platform,

    -- Numerics
    max_score,
    weight,

    -- Booleans
    -- Dates
    -- Timestamps
    db_updated_at

    -- Semi-structured data

from
    {{ ref('playvox_api__scorecards_sections') }}
