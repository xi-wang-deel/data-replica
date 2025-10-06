--stg_playvox_deel__scorecards_answers.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'scorecard_answer_key',
    enabled = false
) }}

select
    --Primary Key
    scorecard_answer_key,

    -- IDs
    answer_id,
    scorecard_id,
    question_id,
    section_id,

    -- Strings
    format,
    type,
    value,
    label,
    platform,

    -- Numerics
    -- Booleans
    is_group_fail,

    -- Dates
    -- Timestamps
    db_updated_at,
    -- Semi-structured data
    feedback


from
    {{ ref('playvox_api__scorecards_answers') }}
