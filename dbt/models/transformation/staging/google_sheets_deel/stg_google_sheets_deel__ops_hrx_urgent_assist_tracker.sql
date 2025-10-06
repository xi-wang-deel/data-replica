-- stg_google_sheets_deel__ops_hrx_urgent_assist_tracker.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['hourly']
) }}

with final as (
    select
        -- Primary Key
        _row as hrx_urgent_assist_tracker_id,

        -- IDs

        -- Strings
        assist_link as hrx_urgent_request_slack_link,
        escalation_reason as hrx_urgent_request_escalation_reason,
        ops_manager_on_call as hrx_ops_manager_on_call,
        reject_reason as hrx_reject_reason,
        remarks as hrx_remarks,
        status as hrx_status,
        urgent_topic as hrx_urgent_topic,
        real_issue_yn as hrx_real_issue_yn,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        close_time as hrx_urgent_request_close_time_raw,
        review_time as hrx_urgent_request_review_time_raw,
        inserted_at as hrx_data_ingested_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'hrx_urgent_assist_tracker') }}
)

select *
from final
