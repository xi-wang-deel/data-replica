--stg_playvox_deel__evaluations_feedback.sql

{{ config(
    materialized = 'view',
    schema = 'playvox',
    tags = ['playvox'],
    enabled = false
) }}

select
    --Primary Key

    -- IDs
    evaluation_id,
    section_id,
    question_id,
    answer_id,
    feedback_id,

    -- Strings
    value,
    platform

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps

    -- Semi-structured data

from
    {{ ref('playvox_api__evaluations_feedback') }}
