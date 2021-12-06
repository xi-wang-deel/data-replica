{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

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
    tic.ticket_form_id,
    tic.type,
    tic.url,
    tic.via_channel,
    tic.via_source_from_id,
    tic.via_source_from_title,
    tic.via_source_rel,
    tic.custom_root_cause_employee_experience_,
    tic.custom_root_cause_support,
    tag.tag as tag_name,
    case 
        when 
            lower(tic.custom_root_cause_support) like 'integration%'
            or lower(tag.tag) like '%integration%' 
            then 'Integrations'
        when 
            lower(tic.custom_root_cause_support) like 'account%'
            or lower(tag.tag) in ('account_setup', 'account_verification', 'compliance/legal', 'edd_verification',
                                    'deel_perks', 'deel_insurance', 'possible_ato', 'delete_account', 'email_change',
                                    'login_issues', 'notifications', 'team_settings')
            then 'Home'
        when 
            lower(tic.custom_root_cause_support) like 'eor%'
            or lower(tag.tag) like '%eor%' 
            then 'EOR'
        when 
            lower(tic.custom_root_cause_support) like 'payment%'
            and (lower(tag.tag) like '%payment%' 
                or lower(tag.tag) like '%withdrawal%')
            then 'Payments'
        when 
            lower(tic.custom_root_cause_support) like 'contractor%'
            or (lower(tag.tag) like '%contract%' 
                and lower(tag.tag) not like '%account%'
                and lower(tag.tag) not like '%payment%' 
                and lower(tag.tag) not like '%withdrawal%')
            then 'Contracts' 
        else 'Other' 
    end as team_name,
    tic.custom_role,
    'test' as custom_github_issue,
    'test' as custom_relevant_integration,
    'test' as custom_ticket_type,
    case
        when datediff('day',tic.created_at,current_date()) > 30 then ' 30 days +'
        else to_char(tic.created_at,'yyyy-mm-dd')
    end as created_date_category
from {{ source('zendesk_support', 'ticket') }} as tic
   left join {{ ref('zd_tickets_tag') }} as tag on tag.ticket_id = tic.id
