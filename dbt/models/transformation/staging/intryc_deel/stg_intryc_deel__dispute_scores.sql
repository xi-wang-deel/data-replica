--stg_intryc_deel__dispute_scores.sql

{{ config(
    materialized = 'table',
    schema = 'intryc_deel',
    tags = ['hourly']
) }}

select
    --Primary Key
    dispute_score_id,

    -- IDs
    dispute_id,
    run_id as schedule_run_id,

    -- Strings
    criterion_name,
    status as dispute_status,
    outcome as dispute_outcome,
    comments as dispute_comments,
    disputant_comment,
    resolution_comment,
    disputant_name,
    disputant_email,
    evaluator_name,
    evaluator_email,
    resolved_by_name,
    resolved_by_email,
    metadata_filename,

    -- Numerics
    disputed_rating_score,
    proposed_rating_score,
    metadata_file_row_number,

    -- Booleans
    iff(is_disputed_rating_skipped = 'f', false, true) as is_disputed_rating_skipped,
    iff(is_proposed_rating_skipped = 'f', false, true) as is_proposed_rating_skipped,
    iff(outcome in ('ACCEPTED', 'PARTIALLY_ACCEPTED'), true, false) as is_accepted,

    -- Dates

    -- Timestamps
    run_timestamp::timestamp as run_at,
    metadata_file_last_modified::timestamp as metadata_file_last_modified_at

    -- Semi-structured data

from
    {{ source('api', 't_getsentify_dispute_scores') }}
qualify row_number() over (partition by dispute_id order by run_timestamp desc) = 1
