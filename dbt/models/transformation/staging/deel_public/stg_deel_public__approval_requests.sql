-- stg_deel_public__approval_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'approval_request_id',
    tags = ['hourly', 'approvals','test-tag']
  )
}}

with final as (
    select
        -- IDs
        id as approval_request_id,
        approval_policy_id,
        external_id,
        public_id,
        requester_hris_profile_id,
        requester_profile_id,
        subject_hris_profile_id,
        subject_profile_id,

        -- Strings
        lower(domain) as domain,
        lower(request_status) as request_status,
        requester_message,

        -- Numerics

        -- Booleans
        should_skip_events,
        should_skip_notifications,
        is_resolution_event_acked,

        -- Dates

        -- Timestamps
        requested_at::timestamp_tz as requested_at,
        updated_at::timestamp_tz as updated_at,
        resolution_event_last_sent_at::timestamp_tz as resolution_event_last_sent_at,

        -- Semi-structured data
        parse_json(request_details) as request_details

    from {{ source('deel_public_stream', 'approval_requests') }}
    where
        "_meta/op" != 'd'
)

select *
from final
