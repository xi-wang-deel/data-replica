-- slack_deel__ops_urgent_requests.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        urgent_request_id,

        -- Strings
        urgent_request_escalation_reason,
        urgent_request_root_cause,
        urgent_request_team,
        urgent_request_slack_link,
        urgent_request_priority,
        urgent_request_submitted_by,
        urgent_request_country,


        -- Numbers
        urgent_request_reassignment_count,


        -- Booleans
        urgent_request_is_non_urgent,


        -- Dates


        -- Timestamps
        urgent_request_created_at,
        urgent_request_first_reply_at,
        urgent_request_resolved_at,
        _fivetran_synced

        -- JSON

    from {{ ref('stg_google_sheets_deel__ops_urgent_requests') }}
)

select *
from final
