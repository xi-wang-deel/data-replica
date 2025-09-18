--stg_playvox_deel__scorecards_feedback.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    enabled = false
) }}

select
    --Primary Key

    -- IDs
    feedback_id,
    option_id,
    answer_id,
    scorecard_id,

    -- Strings
    label,
    type,
    value,
    platform,

    -- Numerics

    -- Booleans
    required

    -- Dates

    -- Timestamps

    -- Semi-structured data

from
    {{ ref('playvox_api__scorecards_feedback') }}
