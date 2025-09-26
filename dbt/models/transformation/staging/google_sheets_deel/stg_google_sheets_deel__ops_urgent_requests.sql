-- stg_google_sheets_deel__ops_urgent_requests.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['zendesk_support']
  )
}}

with final as (
    select

        -- IDs
        _row as urgent_request_id,

        -- Strings
        escalation_reason as urgent_request_escalation_reason,
        root_cause as urgent_request_root_cause,
        team as urgent_request_team,
        assist_link as urgent_request_slack_link,
        priority as urgent_request_priority,
        submitted_by as urgent_request_submitted_by,
        country as urgent_request_country,


        -- Numbers
        try_to_number(reassignment_count) as urgent_request_reassignment_count,


        -- Booleans
        try_to_boolean(non_urgent) as urgent_request_is_non_urgent,
        iff(upper(jirazendesk_ticket) = 'YES', true, false) as has_jira_zendesk_ticket,


        -- Dates


        -- Timestamps
        try_to_timestamp(date::text) as urgent_request_created_at,
        iff(
            try_to_timestamp(frt) < try_to_timestamp(date::text),
            try_to_timestamp(date::text),
            try_to_timestamp(frt)
        ) as urgent_request_first_reply_at,
        iff(
            try_to_timestamp(trt) < try_to_timestamp(date::text),
            try_to_timestamp(date::text),
            try_to_timestamp(trt)
        ) as urgent_request_resolved_at,
        inserted_at::timestamp_tz as _fivetran_synced


    from
        {{ source('google_sheets_inhouse_ingestion', 'ops_urgent_requests') }}
)

select * from final
