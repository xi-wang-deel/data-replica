-- stg_deel_public__approval_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'approval_request_id',
    tags = ['hourly', 'approvals']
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
        requested_at,
        updated_at,
        resolution_event_last_sent_at,

        -- Semi-structured data
        request_details

    from {{ source('deel_public', 'approval_requests') }}
    where
        _fivetran_deleted = false
)

select *
from final
