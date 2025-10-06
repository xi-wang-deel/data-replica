-- int_slack_deel__ops_urgent_requests.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

-- Main urgent requests from the ops_urgent_requests Google Sheet
with urgent_requests_base as (
    select *
    from {{ ref('stg_google_sheets_deel__ops_urgent_requests') }}
),

-- Additional HRX tracking data for urgent assists (closed requests only)
hrx_tracking_data as (
    select *
    from {{ ref('base_slack_deel__hrx_urgent_assist_tracker') }}
    where hrx_is_closed = true
),

-- Slack user lookup for HRX operations manager details
slack_manager_lookup as (
    select *
    from {{ ref('stg_slack_deel__users') }}
    where
        is_deactivated = false
        and is_bot = false
    -- Remove all duplicates based on profile_display_name to prevent wrong assignments
    qualify count(*) over (partition by lower(profile_display_name)) = 1
),

final as (
    select
        -- Primary Key
        ur.urgent_request_id,

        -- IDs
        slack_mgr.slack_user_id as hrx_manager_slack_user_id,

        -- Strings
        ur.urgent_request_escalation_reason,
        ur.urgent_request_root_cause,
        ur.urgent_request_team,
        ur.urgent_request_slack_link,
        ur.urgent_request_priority,
        ur.urgent_request_submitted_by,
        hrx.hrx_ops_manager_on_call,
        hrx.hrx_reject_reason,
        hrx.hrx_urgent_topic,
        slack_mgr.profile_first_name as hrx_manager_first_name,
        slack_mgr.profile_last_name as hrx_manager_last_name,
        concat(slack_mgr.profile_first_name, ' ', slack_mgr.profile_last_name) as hrx_manager_full_name,
        slack_mgr.profile_email as hrx_manager_email,
        ur.urgent_request_country,

        -- Numerics
        ur.urgent_request_reassignment_count,

        -- Booleans
        ur.urgent_request_is_non_urgent,
        ur.has_jira_zendesk_ticket,
        hrx.hrx_is_closed,

        -- Dates

        -- Timestamps
        ur.urgent_request_created_at,
        ur.urgent_request_first_reply_at,
        ur.urgent_request_resolved_at,
        hrx.hrx_closed_at,
        ur._fivetran_synced

        -- Semi-structured data

        -- Other

    from urgent_requests_base as ur
        left join hrx_tracking_data as hrx
            on ur.urgent_request_slack_link = hrx.hrx_urgent_request_slack_link
        left join slack_manager_lookup as slack_mgr
            on lower(replace(hrx.hrx_ops_manager_on_call, '@', '')) = lower(slack_mgr.profile_display_name)
)

select *
from final
