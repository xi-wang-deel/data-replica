{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with escalated as (
    select
        tic.id as ticket_id,
        case
            when tg.tag = 'escalate_to_emp_exp'
            then 'Escalated to ex'
            when tg.tag in ( 'escalate_to_kyc', 'escalate_to_emp_exp', 'escalate_to_sales', 'escalate_to_csm', 'jira_escalated')
            then 'Escalated by cx'
        end as escalation_type,
        min(tg.updated) as escalated_at
    from {{ source('zendesk_support', 'ticket') }} as tic
    left join {{ source('zendesk_support', 'ticket_tag_history') }} tg on tg.ticket_id = tic.id
    where tg.tag in ( 'escalate_to_emp_exp', 'escalate_to_kyc', 'escalate_to_emp_exp', 'escalate_to_sales', 'escalate_to_csm', 'jira_escalated')
    group by 1,2
)

select distinct
    e.ticket_id,
    e.escalation_type,
    e.escalated_at,
    first_value(case when g.name in ( 'Employee Experience L1', 'Employee Experience L2') then comm.created end) over(partition by comm.ticket_id order by comm.created) as first_ex_comment_created,
    first_value(case when g.name in ( 'Employee Experience L1', 'Employee Experience L2') then comm.body end) over(partition by comm.ticket_id order by comm.created) as first_ex_comment_body,
    first_value(case when g.name in ( 'Employee Experience L1', 'Employee Experience L2') then u.signature end) over(partition by comm.ticket_id order by comm.created) as first_ex_comment_signature,
    first_value(case when g.name in ( 'Employee Experience L1', 'Employee Experience L2') then u.email end) over(partition by comm.ticket_id order by comm.created) as first_ex_comment_email,
    count(case when g.name in ( 'Employee Experience L1', 'Employee Experience L2') then comm.id end) over(partition by comm.ticket_id) as count_comments_from_ex,
    first_value(case when g.name in ( 'Employee Experience L1', 'Employee Experience L2') then comm.created end) over(partition by comm.ticket_id order by comm.created desc) as last_comment_created

from escalated e
left join {{ source('zendesk_support', 'ticket_comment') }} comm on e.ticket_id = comm.ticket_id and comm.created >= e.escalated_at and comm.public = true
left join {{ source('zendesk_support', 'user') }} u on u.id = comm.user_id
left join {{ source('zendesk_support', 'group_member') }} grm on u.id = grm.user_id
left join raw.zendesk_support."GROUP" g on g.id = grm.group_id
where (g.name in ('Employee Experience L1', 'Employee Experience L2', 'Support L1', 'Support L2') or comm.id is null)