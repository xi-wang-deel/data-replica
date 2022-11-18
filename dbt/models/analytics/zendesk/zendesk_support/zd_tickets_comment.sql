{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with assignee_group as (
    select
        gm.user_id,
        count(distinct case when g.name in ('Employee Experience', 'Employee Experience L2', 'HR Experience') then gm.user_id end) as is_employee_experience,
        count(distinct case when g.name in ('Support L1', 'Support L1') then gm.user_id end) as is_customer_support,
        count(distinct case when g.name in ('Payroll') then gm.user_id end) as is_payroll
    from {{ source('zendesk_support', 'group_member') }} gm
    left join raw.zendesk_support."GROUP" g on g.id = gm.group_id
group by 1
)

select

    tc.id,
    tc.ticket_id,
    tc.created,
    tc.body,
    tc.facebook_comment,
    tc.public,
    tc.tweet,
    tc.user_id,
    tc.voice_comment,
    tc.via_channel,
    iff(ag.user_id is not null, true, false) as is_deel_agent,
    iff(ag.is_employee_experience = 1, true, false) as is_employee_experience,
    iff(ag.is_customer_support = 1, true, false) as is_customer_support,
    iff(ag.is_payroll = 1, true, false) as is_payroll,
    case
        when tc.user_id = t.requester_id then 'Requester'
        when is_deel_agent = true then 'Agent'
        else 'Other'
    end as comment_author_role
from {{ source('zendesk_support', 'ticket_comment') }} tc
left join {{ source('zendesk_support', 'ticket') }} t on t.id = tc.ticket_id
left join assignee_group ag on ag.user_id = tc.user_id
