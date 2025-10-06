-- fact_approval_requests

{{
  config(
    materialized = 'table',
    schema = 'deel_hr',
    unique_key = 'approval_request_id',
    tags = ['deel_hr', 'hourly', 'approvals']
    )
}}

with final as (
    select
        approval_requests.approval_request_id,
        approval_requests.approval_policy_id,
        approval_requests.external_id,
        approval_requests.public_id,
        approval_requests.requester_hris_profile_id,
        approval_requests.requester_profile_id,
        approval_requests.subject_hris_profile_id,
        approval_requests.subject_profile_id,
        approval_requests.domain,
        approval_requests.request_status,
        approval_requests.requester_message,
        approval_requests.should_skip_events,
        approval_requests.should_skip_notifications,
        approval_requests.is_resolution_event_acked,
        approval_requests.requested_at as request_requested_at,
        approval_requests.updated_at as request_updated_at,
        approval_requests.resolution_event_last_sent_at,
        approval_requests.request_details[0]['reason']::string is not null as does_request_have_reason,
        approval_requests.request_status in ('approved', 'rejected') as does_policy_have_engagement,
        datediff(minutes, approval_requests.requested_at, approval_requests.updated_at) as minutes_to_resolve_request,

        approval_policies.organization_id,
        approval_policies.approval_policy_description,
        approval_policies.approval_policy_domain,
        approval_policies.approval_policy_name,
        approval_policies.reminder as policy_reminder,
        approval_policies.created_by as policy_created_by,
        approval_policies.modified_by as policy_modified_by,
        approval_policies.is_deletable as is_policy_deletable,
        approval_policies.is_editable as is_policy_editable,
        approval_policies.has_reminder as policy_has_reminder,
        approval_policies.has_notification as policy_has_notification,
        approval_policies.created_at as policy_created_at,
        approval_policies.modified_at as policy_modified_at,
        approval_policies.notification_types,
        approval_policies.created_at != approval_policies.modified_at and approval_policies.modified_by != -100 as is_approval_policy_modified

    from {{ ref('stg_deel_public__approval_requests') }} as approval_requests
        inner join {{ ref('stg_deel_public__approval_policies') }} as approval_policies
            on approval_requests.approval_policy_id = approval_policies.approval_policy_id
)

select * from final
