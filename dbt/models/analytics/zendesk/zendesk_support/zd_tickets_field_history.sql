{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with tag_long_hold_exit as (
    select
       t.tag,
       t.tagged,
       t.ticket_id,
       t.updated
    from {{ source('zendesk_support', 'ticket_tag_history') }} as t
    where t.tagged = 'TRUE'
      and t.tag = 'long_hold_exit'
),

reopening_status as (
    select
        t.ticket_id,
        t.field_name,
        t.updated,
        t.user_id,
        t.value,
        tth.tag,
        ur.name as user_name,
        ur.role as user_role,
        lag(t.value) over (partition by t.ticket_id order by t.updated asc) as previous_status,
        lag(t.user_id) over (partition by t.ticket_id order by t.updated asc) as previous_user,
        lag(ur.name) over (partition by t.ticket_id order by t.updated asc) as previous_user_name,
        lag(t.updated) over (partition by t.ticket_id order by t.updated asc) as previous_status_update,
        lead(t.value) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as following_status,
        lead(t.user_id) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as following_user,
        lead(ur.name) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as following_user_name,
        lead(t.updated) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as following_status_update,
        case
           when t.value = 'open' and previous_status in ('hold', 'solved', 'pending')
               and previous_user != t.user_id
               then 'reopened'
           when previous_user = t.user_id
                then null
           else t.value
           end as new_status,
       case
           when t.value = 'open' and following_status in ('hold', 'solved', 'pending')
               then datediff(seconds, t.updated, following_status_update)
           end as time_handling,
        case
            when t.value = 'open' and previous_status in ('solved') and (ur.role = 'end-user' or t.user_id = -1) then 'end_user'
            when t.value = 'open' and previous_status in ('hold') and (ur.role = 'end-user' or t.user_id = -1) and tth.tag is null then 'end_user'
            when t.value = 'open' and previous_status in ('solved') and ur.role in ('agent', 'admin') then 'agent'
            when t.value = 'open' and previous_status in ('hold', 'solved') and ur.name in ('Jira Integration', 'Anilcan Durak') then 'jira'
            when t.value = 'open' and previous_status in ('hold') and t.user_id = -1 and tth.tag = 'long_hold_exit' then 'long_on_hold'
        end as reopened_by
    from
         {{ source('zendesk_support', 'ticket_field_history') }} as t
    left join {{ source('zendesk_support', 'user') }} as ur
            on t.user_id = ur.id
    left join tag_long_hold_exit as tth
            on tth.ticket_id = t.ticket_id
            and tth.updated = t.updated
    where t.field_name = 'status'
),

calculations as (
    select
        ticket_id,
        field_name,
        updated,
        user_id,
        value,
        tag,
        user_name,
        user_role,
        new_status,
        time_handling,
        previous_status,
        previous_user,
        previous_user_name,
        previous_status_update,
        lag(new_status) over (partition by ticket_id order by updated asc) as previous_new_status,
        lead(new_status) over (partition by ticket_id order by updated asc) as following_new_status,
        iff(reopened_by is not null, true, false) as was_reopened,
        reopened_by,
        following_status,
        following_user,
        following_user_name,
        following_status_update
    from reopening_status
),

support_people as (
    select distinct u.id as support_user_id
    from
         {{ source('zendesk_support', 'user') }} as u
    left join {{ source('zendesk_support', 'group_member') }} as grm
        on grm.user_id = u.id
    where grm.group_id in ('360007931978')
),

is_update_active as (
    select
        t.ticket_id,
        t.field_name,
        max(t.updated) as last_field_update
    from {{ source('zendesk_support', 'ticket_field_history') }} as t
    group by 1,2
),

agent_lead as (
    select
        u.id,
        u.support_team_lead
        from {{ ref('zd_users') }} as u
    where u.role = 'agent'
)

select
    t.ticket_id,
    coalesce(tcf.title, t.field_name)::string as field_name,
    t.updated,
    coalesce(tfo.name, t.value)::string as value,
    iff(t.field_name = '360026775198', t.value, null) as root_cause,
    iff(t.field_name = '1900004961013', t.value, null) as deel_advance_root_cause,
    case
        when iua.last_field_update is not null then 'Yes' else 'No' end as is_update_active,
    case
        when root_cause ilike 'payments%' then 'Payments'
        when root_cause ilike 'integrations%' then 'Integrations'
        when root_cause ilike 'contractor_contracts%' then 'Contracts'
        when root_cause ilike 'eor%' then 'EOR'
        when root_cause ilike 'product%' then 'Home'
        when root_cause ilike 'account%' then 'Home'
        else 'other'
    end as root_cause_team,
    t.user_id,
    ur.name as user_name,
    ur.role as user_role,
    al.support_team_lead,
    g.name as group_name,
    case when g.name is not null then t.updated end as group_updated_at,
    last_value(group_name ignore nulls) over (partition by t.ticket_id order by t.updated, group_name rows between unbounded preceding and current row) as group_assigned,
     --case when t.field_name = 'assignee_id' and t.value  is not null then t.updated end as assignee_updated_at,
    --last_value(ur.name ignore nulls) over (partition by t.ticket_id order by t.updated, ur.name rows between unbounded preceding and current row) as agent_assigned,
    case
        when (sp.support_user_id is not null
            and t.user_id not in ('387334646758', '384010408438'))
            then 'Yes'
    end as is_support_l1_group,
    case
        when t.value = 'open' and (ca.previous_new_status in ('new') or ca.previous_new_status is null) then ca.previous_new_status
        when t.value = 'open' and ca.previous_status in ('hold', 'solved') and ca.reopened_by is not null then 'reopened'
    end as new_status,
    ca.previous_status,
    ca.following_user as assigned_agent_id,
    ca.following_user_name as assigned_agent,
    al2.support_team_lead as assigned_agent_team_lead,
    ur2.role as assigned_agent_role,
    case
        when (sp2.support_user_id is not null)
            then 'Yes'
    end as is_agent_support_l1_group,
    ca.was_reopened,
    ca.tag,
    ca.reopened_by,
    ca.time_handling,
    iff(ca.time_handling is not null, ca.previous_status_update, null) as following_status_update
from {{ source('zendesk_support', 'ticket_field_history') }} as t
    left join {{ source('zendesk_support', 'user') }} as ur
            on t.user_id = ur.id
    left join calculations as ca
            on ca.ticket_id = t.ticket_id
            and ca.field_name = t.field_name
            and ca.updated = t.updated
    left join support_people as sp
            on sp.support_user_id = ur.id
    left join {{ source('zendesk_support', 'ticket_custom_field') }} as tcf
            on t.field_name::string = tcf.id::string
    left join {{ source('zendesk_support', 'ticket_field_option') }} as tfo
            on t.value::string = tfo.value::string
    left join is_update_active as iua
            on t.ticket_id = iua.ticket_id
            and t.field_name = iua.field_name
            and t.updated = iua.last_field_update
    left join agent_lead as al
            on al.id = t.user_id
    left join agent_lead as al2
            on al2.id = ca.following_user
    left join {{ source('zendesk_support', 'user') }} as ur2
            on ca.following_user = ur2.id
    left join support_people as sp2
            on sp2.support_user_id = ca.following_user
    left join raw.zendesk_support."GROUP" as g
            on g.id::string = t.value::string

