{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    id, 
    allow_channelback,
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
    tag.tag as tag_name,
    case 
        when 
            lower(custom_root_cause_support) like 'integration%' 
            or lower(tag.tag) like '%integration%' 
            then 'Integrations'
        when 
            lower(custom_root_cause_support) like 'account%' 
            or lower(tag.tag) in ('account_setup', 'account_verification',  'compliance/legal', 'edd_verification',
                                    'deel_perks', 'deel_insurance', 'possible_ato', 'delete_account', 'email_change',
                                    'login_issues', 'notifications', 'team_settings')
            then 'Home'
        when 
            lower(custom_root_cause_support) like 'eor%' 
            or lower(tag.tag) like '%eor%' 
            then 'EOR'
        when 
            lower(custom_root_cause_support) like 'payment%' 
            and (lower(tag.tag) like '%payment%' 
                or lower(tag.tag) like '%withdrawal%')
            then 'Payments'
        when 
            lower(custom_root_cause_support) like 'contractor%' 
            or (lower(tag.tag) like '%contract%' 
                and lower(tag.tag) not like '%account%'
                and lower(tag.tag) not like '%payment%' 
                and lower(tag.tag) not like '%withdrawal%')
            then 'Contracts' 
        else 'Other' 
    end as team_name,
    custom_role,
    'test' as custom_github_issue,
    'test' as custom_relevant_integration,
    'test' as custom_ticket_type
from {{ source('zendesk_support', 'ticket') }} as tic
   left join {{ref('zd_tickets_tag')}} as tag on tag.ticket_id = tic.id
