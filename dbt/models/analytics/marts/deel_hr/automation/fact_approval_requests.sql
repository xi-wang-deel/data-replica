-- fact_approval_requests

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    unique_key = 'approval_request_id',
    tags = ['deel_hr', 'hourly', 'approvals']
    )
}}

with final as (
    select
        approval_request_id,
        approval_policy_id,
        external_id,
        public_id,
        requester_hris_profile_id,
        requester_profile_id,
        subject_hris_profile_id,
        subject_profile_id,
        domain,
        request_status,
        requester_message,
        should_skip_events,
        should_skip_notifications,
        is_resolution_event_acked,
        request_requested_at,
        request_updated_at,
        resolution_event_last_sent_at,
        does_request_have_reason,
        does_policy_have_engagement,
        minutes_to_resolve_request,
        organization_id,
        approval_policy_description,
        approval_policy_domain,
        approval_policy_name,
        policy_reminder,
        policy_created_by,
        policy_modified_by,
        is_policy_deletable,
        is_policy_editable,
        policy_has_reminder,
        policy_has_notification,
        policy_created_at,
        policy_modified_at,
        notification_types,
        is_approval_policy_modified
    from {{ ref('int_approval_requests') }}
)

select * from final
