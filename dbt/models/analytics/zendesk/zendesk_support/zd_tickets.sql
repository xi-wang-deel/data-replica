{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select
    tic.id,
    tic.allow_channelback,
    tic.assignee_id,
    tic.brand_id,
    tic.created_at,
    tic.description,
    tic.due_at,
    tic.external_id,
    tic.forum_topic_id,
    tic.group_id,
    tic.has_incidents,
    tic.is_public,
    tic.updated_at,
    tic.organization_id,
    tic.priority,
    tic.problem_id,
    tic.recipient,
    tic.requester_id,
    tic.status,
    tic.subject,
    tic.submitter_id,
    ur.name as submitter_name,
    ur.role as submitter_role,
    tic.ticket_form_id,
    tic.type,
    tic.url,
    tic.via_channel,
    tic.via_source_from_id,
    tic.via_source_from_title,
    tic.via_source_rel,
    tic.custom_root_cause_employee_experience_,
    tic.custom_root_cause_support,
    tic.custom_role,
    tic.custom_jira_active_,
    tic.custom_issue_type,
    tic.custom_manual_kyc_root_cause,
    tic.custom_country,
    tic.custom_new_kyc_request_root_cause,
    tic.custom_sunshine_user_id,
    tic.custom_sunshine_conversation_id,
    tic.custom_agent_csat_score,
    tic.custom_deel_cs_csat_score,
    tic.custom_csat_reason,
    tic.custom_agent_empathy_score,
    tic.custom_agent_resolution,
    tic.custom_other_feedback,
    --tic.custom_deel_advance_root_causes, --needs to be added by ops
    'test' as custom_github_issue,
    'test' as custom_relevant_integration,
    'test' as custom_ticket_type,
    case
        when datediff('day',tic.created_at,current_date()) > 30 then ' 30 days +'
         else to_char(tic.created_at,'yyyy-mm-dd')
    end as created_date_category
from {{ source('zendesk_support', 'ticket') }} as tic
    left join {{ source('zendesk_support', 'user') }} as ur
            on tic.submitter_id = ur.id
