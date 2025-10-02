--stg_intryc_deel__evaluations.sql

{{ config(
    materialized = 'table',
    schema = 'intryc_deel',
    tags = ['hourly'],
    unique_key = 'evaluation_id'
) }}

select
    --Primary Key
    evaluation_id,

    -- IDs
    intryc_ticket_id,
    ticket_id as zendesk_ticket_id,
    run_id as schedule_run_id,

    -- Strings
    evaluation_status,
    scorecard_name,
    workload_name,
    lower(reason) as reason,
    comment as evaluation_comment,
    evaluator_name,
    evaluator_email,
    reviewee_name,
    reviewee_email,
    metadata_filename,
    sampling_rule_name,
    category_name,
    completed_evaluation_status,
    coalesce(help_desk, 'ZENDESK') as conversation_type,

    -- Numerics
    scorecard_pass_rate,
    score_rate as score,
    metadata_file_row_number,
    duration_seconds as evaluation_duration_in_seconds,

    -- Booleans
    iff(value = 'FAIL', false, true) as is_passed,

    -- Dates

    -- Timestamps
    created_at::timestamp as created_at,
    updated_at::timestamp as updated_at,
    completed_at::timestamp as completed_at,
    last_edited_at::timestamp as last_edited_at,
    run_timestamp::timestamp as run_at,
    metadata_file_last_modified::timestamp as metadata_file_last_modified_at

    -- Semi-structured data

from
    {{ source('api', 't_getsentify_evaluations') }}
qualify row_number() over (partition by evaluation_id order by run_timestamp desc) = 1
