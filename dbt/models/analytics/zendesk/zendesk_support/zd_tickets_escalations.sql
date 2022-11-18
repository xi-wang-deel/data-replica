{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with escalated as (
    select
        tic.id as ticket_id,
        min(tg.updated) as escalated_at
    from {{ source('zendesk_support', 'ticket') }} as tic
    left join {{ source('zendesk_support', 'ticket_tag_history') }} tg on tg.ticket_id = tic.id
    where tg.tag in ('escalate_to_emp_exp')
    group by 1
)

select distinct
    e.ticket_id,
    e.escalated_at,
    first_value(comm.created) over(partition by comm.ticket_id order by comm.created) as first_ex_comment_created,
    first_value(comm.body) over(partition by comm.ticket_id order by comm.created) as first_ex_comment_body,
    first_value(u.signature) over(partition by comm.ticket_id order by comm.created) as first_ex_comment_signature,
    first_value(u.email) over(partition by comm.ticket_id order by comm.created) as first_ex_comment_email,
    count(comm.id) over(partition by comm.ticket_id) as count_comments_from_ex,
    first_value(comm.created) over(partition by comm.ticket_id order by comm.created desc) as last_comment_created

from escalated e
left join {{ source('zendesk_support', 'ticket_comment') }} comm on e.ticket_id = comm.ticket_id and comm.created >= e.escalated_at and comm.public = true
left join {{ source('zendesk_support', 'user') }} u on u.id = comm.user_id
left join {{ source('zendesk_support', 'group_member') }} grm on u.id = grm.user_id
left join raw.zendesk_support."GROUP" g on g.id = grm.group_id
where (g.name in ('Employee Experience L1', 'Employee Experience L2', 'Employee Experience', 'HR Experience') or comm.id is null)