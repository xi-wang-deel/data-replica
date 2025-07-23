--stg_intryc_deel__disputes.sql

{{ config(
    materialized = 'table',
    schema = 'intryc_deel',
    tags = ['hourly']
) }}

select
    --Primary Key
    dispute_id,

    -- IDs
    intryc_ticket_id,
    evaluation_id,
    ticket_id as zendesk_ticket_id,
    run_id as schedule_run_id,

    -- Strings
    status as dispute_status,
    outcome as dispute_outcome,
    disputant_name,
    disputant_email,
    evaluator_name,
    evaluator_email,
    resolved_by_name,
    resolved_by_email,
    metadata_filename,

    -- Numerics
    metadata_file_row_number,

    -- Booleans
    iff(outcome in ('ACCEPTED', 'PARTIALLY_ACCEPTED'), true, false) as is_accepted,

    -- Dates

    -- Timestamps
    created_at::timestamp as created_at,
    updated_at::timestamp as updated_at,
    submitted_at::timestamp as submitted_at,
    run_timestamp::timestamp as run_at,
    metadata_file_last_modified::timestamp as metadata_file_last_modified_at

    -- Semi-structured data

from
    {{ source('api', 't_getsentify_disputes') }}
qualify row_number() over (partition by evaluation_id order by run_timestamp desc) = 1
