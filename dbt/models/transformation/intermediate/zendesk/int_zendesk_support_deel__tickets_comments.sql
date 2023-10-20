{{ config(
    materialized = "table",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with assignee_group as (
    select
        gm.user_id,
        count(distinct case when g.name in ('Employee Experience', 'Employee Experience L2', 'HR Experience') then gm.user_id end)
            as is_employee_experience,
        count(distinct case when g.name in ('Support L1', 'Support L1') then gm.user_id end) as is_customer_support,
        count(distinct case when g.name in ('Payroll') then gm.user_id end) as is_payroll
    from {{ ref('stg_zendesk_support_deel__groups_members') }} as gm
        left join {{ ref('stg_zendesk_support_deel__groups') }} as g
            on gm.group_id = g.group_id
    group by 1
)

select

    -- IDs
    tc.comment_id,
    tc.ticket_id,
    tc.user_id,

    -- Strings
    tc.body,
    tc.via_channel,
    case
        when tc.user_id = t.requester_id then 'Requester'
        when iff(ag.user_id is not null, true, false) = true then 'Agent'
        else 'Other'
    end as comment_author_role,

    -- Numerics


    -- Booleans
    tc.is_facebook_comment,
    tc.is_public,
    tc.is_tweet,
    tc.is_voice_comment,
    iff(ag.user_id is not null, true, false) as is_deel_agent,
    iff(ag.is_employee_experience = 1, true, false) as is_employee_experience,
    iff(ag.is_customer_support = 1, true, false) as is_customer_support,
    iff(ag.is_payroll = 1, true, false) as is_payroll,

    -- Dates


    -- Timestamps
    tc.created

    -- Semi-structured data


from
    {{ ref('stg_zendesk_support_deel__tickets_comments') }} as tc
    left join
        {{ ref('stg_zendesk_support_deel__tickets') }} as t
        on tc.ticket_id = t.ticket_id
    left join assignee_group as ag
        on tc.user_id = ag.user_id
