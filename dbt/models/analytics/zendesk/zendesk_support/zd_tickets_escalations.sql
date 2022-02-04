{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}


select
    tic.id as ticket_id,
    tg.tag as escalation_type,
    min(tg.updated) as escalated_at
from {{ source('zendesk_support', 'ticket') }} as tic
left join {{ source('zendesk_support', 'ticket_tag_history') }} tg on tg.ticket_id = tic.id
where tg.tag in ('jira_escalated', 'escalate_to_emp_exp', 'escalation_outside_of_zendesk', 'escalate_to_kyc', 'escalated_to_peopleops')
group by 1,2