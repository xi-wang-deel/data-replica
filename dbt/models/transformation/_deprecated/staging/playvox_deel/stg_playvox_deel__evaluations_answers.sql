--stg_playvox_deel__evaluations_answers.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    unique_key = 'answer_key',
    enabled = false
) }}

select
    --Primary Key
    answer_key,

    -- IDs
    answer_id,
    evaluation_id,
    section_id,
    question_id,

    -- Strings
    answer_type,
    comment,
    feedback,
    platform,

    -- Numerics
    value,

    -- Booleans

    -- Dates

    -- Timestamps
    db_updated_at
    -- Semi-structured data

from
    {{ ref('playvox_api__evaluations_answers') }}
