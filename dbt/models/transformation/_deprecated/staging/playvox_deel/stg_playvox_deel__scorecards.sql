--stg_playvox_deel__scorecards.sql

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
    scorecard_id,
    site_id,

    -- Strings
    name,
    status,
    type,
    cloned_from,
    reference_name,
    description,
    created_by,
    evaluations_scheduled,
    platform,

    -- Numerics
    effectiveness_goal,
    max_score,
    total_questions,
    checkbox_threshold,
    target,

    -- Booleans
    pre_check_answers,
    reference_required,
    has_two_steps_approval,

    -- Dates

    -- Timestamps
    created_at_readable,
    last_evaluation_readable,
    last_evaluation,
    updated_at_readable,
    created_at,
    updated_at,

    -- Semi-structured data
    team_ids,
    custom_fields,
    custom_reports

from
    {{ ref('playvox_api__scorecards') }}
