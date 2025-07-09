--stg_intryc_deel__evaluations_questions_scores.sql

{{ config(
    materialized = 'view',
    schema = 'intryc_deel',
    tags = ['hourly'],
    unique_key = 'evaluation_score_id'
) }}

select
    --Primary Key
    evaluation_score_id,

    -- IDs
    evaluation_id,
    run_id as schedule_run_id,

    -- Strings
    criterion_name,
    criterion_group,
    split_part(split_part(replace(selected_root_causes, '","', '", "'), '{', 2), '}', 1) as criterion_root_cause, -- replace double quotes with a placeholder and strip leading and tailing “{}" as criterion_root_cause,
    lower(mode) as question_mode,
    selected_rating_name,
    nullif(comment, '') as question_comment,
    metadata_filename,

    -- Numerics
    selected_rating_score as question_score,
    max_rating_score as max_question_score,
    metadata_file_row_number,

    -- Booleans
    iff(is_required = 't', true, false) as is_required,
    iff(is_rating_skipped = 't', true, false) as is_rating_skipped,

    -- Dates
    -- Timestamps
    run_timestamp as run_at,
    metadata_file_last_modified as metadata_file_last_modified_at

    -- Semi-structured data

from
    {{ source('api', 't_getsentify_evaluation_scores') }}
where evaluation_score_id is not null
qualify row_number() over (partition by evaluation_score_id order by run_timestamp desc) = 1
