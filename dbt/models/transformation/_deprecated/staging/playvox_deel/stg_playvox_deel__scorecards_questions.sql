--stg_playvox_deel__scorecards_questions.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'scorecard_question_key',
    enabled = false
) }}

select
    --Primary Key
    scorecard_question_key,

    -- IDs
    question_id,
    section_id,
    scorecard_id,
    group_id,

    -- Strings
    description,
    type,
    tip,
    component,
    platform,

    -- Numerics
    max_score,
    step,

    -- Booleans
    -- Dates
    -- Timestamps
    db_updated_at

    -- Semi-structured data

from
    {{ ref('playvox_api__scorecards_questions') }}
qualify row_number() over (partition by question_id, section_id, scorecard_id order by db_updated_at desc) = 1
