{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
) }}

with base as (
    select
    escalated_at,
    jira_issue_keys as jira_issue_key,
    zendesk_ticket_ids as zd_ticket_id,
    message,
    sla_breached,
    ticket,
    request,
    assignee_of_jira_ticket,
    assignee_team,
    escalator,
    case
        when message ilike '%SLA Breached%' then split_part(message, 'Request', 1)
        else message
    end as test
    from
    {{ source('api','service_desk_escalations') }}
)

select
    b.escalated_at,
    b.message,
    b.ticket,
    b.request,
    ag.real_name as assignee_of_jira_ticket,
    b.assignee_team,
    re2.department as assignee_rippling_department,
    re2.title as assignee_rippling_title,
    es.real_name as escalator,
    re.department as escalator_rippling_department,
    re.title as escalator_rippling_title,
    b.jira_issue_key,
    b.zd_ticket_id
from
    base as b
left join {{ source('api','slack_users') }} as es
    on es.id = b.escalator
left join {{ source('api','slack_users') }} as ag
    on ag.id = b.assignee_of_jira_ticket
left join raw.deel_public.rippling_employee_report as re
    on re.work_email = es.email
left join raw.deel_public.rippling_employee_report as re2
    on re2.work_email = ag.email

