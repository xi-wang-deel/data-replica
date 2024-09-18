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
        "_ROW" as urgent_request_id,

        -- Strings
        escalation_reason as urgent_request_escalation_reason,
        root_cause as urgent_request_root_cause,
        team as urgent_request_team,
        assist_link as urgent_request_slack_link,


        -- Numbers


        -- Booleans


        -- Dates


        -- Timestamps
        try_to_timestamp("DATE") as urgent_request_created_at,
        iff(
            try_to_timestamp(frt) < try_to_timestamp("DATE"),
            try_to_timestamp("DATE"),
            try_to_timestamp(frt)
        ) as urgent_request_first_reply_at,
        iff(
            try_to_timestamp(trt) < try_to_timestamp("DATE"),
            try_to_timestamp("DATE"),
            try_to_timestamp(trt)
        ) as urgent_request_resolved_at,
        _fivetran_synced


    from
        {{ source('google_sheets', 'ops_urgent_requests') }}
)

select * from final
