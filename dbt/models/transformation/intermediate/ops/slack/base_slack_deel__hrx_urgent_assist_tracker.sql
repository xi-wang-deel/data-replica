-- base_slack_deel__hrx_urgent_assist_tracker.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with final as (
    select
        -- Primary Key
        hrx_urgent_assist_tracker_id,

        -- IDs

        -- Strings
        hrx_urgent_request_slack_link,
        hrx_urgent_request_escalation_reason,
        hrx_ops_manager_on_call,
        hrx_reject_reason,
        hrx_urgent_topic,

        -- Numerics

        -- Booleans
        coalesce(hrx_urgent_request_close_time_raw is not null, false) as hrx_is_closed,

        -- Dates

        -- Timestamps
        case
            when try_to_timestamp(hrx_urgent_request_close_time_raw, 'MON DD, YYYY, HH:MI:SS AM') is not null
                then try_to_timestamp(hrx_urgent_request_close_time_raw, 'MON DD, YYYY, HH:MI:SS AM')
            when try_to_timestamp(hrx_urgent_request_close_time_raw, 'MM/DD/YYYY HH:MI:SS') is not null
                then try_to_timestamp(hrx_urgent_request_close_time_raw, 'MM/DD/YYYY HH:MI:SS')
            else try_to_timestamp(hrx_urgent_request_close_time_raw)
        end as hrx_closed_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_google_sheets_deel__ops_hrx_urgent_assist_tracker') }}

    -- Deduplicate by Slack link, taking the most recent record
    qualify
        row_number() over (
            partition by hrx_urgent_request_slack_link
            order by hrx_data_ingested_at desc, hrx_urgent_assist_tracker_id desc
        ) = 1
)

select *
from final
