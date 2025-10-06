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
        -- Primary Key

        -- IDs
        urgent_request_id,
        hrx_manager_slack_user_id,

        -- Strings
        urgent_request_escalation_reason,
        urgent_request_root_cause,
        urgent_request_team,
        urgent_request_slack_link,
        urgent_request_priority,
        urgent_request_submitted_by,
        hrx_ops_manager_on_call,
        hrx_reject_reason,
        hrx_urgent_topic,
        hrx_manager_first_name,
        hrx_manager_last_name,
        hrx_manager_full_name,
        hrx_manager_email,
        urgent_request_country,

        -- Numerics
        urgent_request_reassignment_count,

        -- Booleans
        urgent_request_is_non_urgent,
        has_jira_zendesk_ticket,
        hrx_is_closed,

        -- Dates

        -- Timestamps
        urgent_request_created_at,
        urgent_request_first_reply_at,
        urgent_request_resolved_at,
        hrx_closed_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

        -- JSON

    from {{ ref('int_slack_deel__ops_urgent_requests') }}
)

select *
from final
