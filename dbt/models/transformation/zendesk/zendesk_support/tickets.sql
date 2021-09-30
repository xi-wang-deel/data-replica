{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select

    id, allow_channelback,
    assignee_id,
    brand_id,
    created_at,
    description,
    due_at,
    external_id,
    forum_topic_id,
    group_id,
    has_incidents,
    is_public,
    updated_at,
    organization_id,
    priority,
    problem_id,
    recipient,
    requester_id,
    status,
    subject,
    submitter_id,
    ticket_form_id,
    type,
    url,
    via_channel,
    via_source_from_id,
    via_source_from_title,
    via_source_rel,
    custom_root_cause_employee_experience_,
    custom_root_cause_support,
    custom_role,
    'test' as custom_github_issue,
    'test' as custom_relevant_integration,
    'test' as custom_ticket_type
from {{ source('zendesk_support', 'ticket') }}
