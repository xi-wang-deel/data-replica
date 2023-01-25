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
    where t.tag = 'long_hold_exit'  -- only implemented starting Jan22
    and t.tagged = 'TRUE'

),

tag_short_hold_exit as (
    select
       t.tag,
       t.tagged,
       t.ticket_id,
       t.updated
    from {{ source('zendesk_support', 'ticket_tag_history') }} as t
    where t.tag = 'short_hold_exit' -- only implemented starting Jan22
    and t.tagged = 'TRUE'
),

requests_internal_help_tag as (
    select
        t.ticket_id,
        t.user_id as tagger_id,
        t.updated
    from {{ source('zendesk_support', 'ticket_tag_history') }} as t
    where t.tag ilike '%internal_help%' -- cause has multiple tags that start like this
    and t.tagged = true
    and t.user_id != 387334646758
    qualify row_number() over(partition by t.ticket_id order by t.updated asc) = 1 -- only care about first tag, that repeats in each automation trigger
),


ticket_created_time as (
    select
       t.ticket_id,
       t.updated as created_at
    from {{ source('zendesk_support', 'ticket_field_history') }} as t
    where t.field_name = 'status'
        and t.value is not null
        and t.value != ''
        qualify row_number() over(partition by t.ticket_id order by t.updated asc) = 1
),

reopening_status as (
select
        t.ticket_id,
        t.field_name,
        t.updated,
        t.user_id,
        t.value,
        coalesce(tth.tag, tsh.tag) as tag,
        ur.name as user_name,
        ur.role as user_role,
        lag(t.value) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as previous_status,
        lag(t.user_id) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as previous_user,
        lag(ur.name) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as previous_user_name,
        lag(t.updated) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as previous_status_update,
        lead(t.value) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as following_status,
        lead(t.user_id) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as following_user,
        lead(ur.name) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as following_user_name,
        lead(t.updated) over (partition by t.ticket_id, t.field_name = 'status' order by t.updated asc) as following_status_update,
       case
           when t.value = 'open' and following_status in ('hold', 'solved', 'pending')
               then datediff(seconds, t.updated, following_status_update)
           end as time_handling,
        case
            when t.value = 'open' and previous_status in ('solved') and (ur.role = 'end-user' or t.user_id = -1) then 'end_user'
            when t.value = 'open' and previous_status in ('hold') and (ur.role = 'end-user' or t.user_id = -1) and tth.tag is null and tsh.tag is null then 'end_user'
            when t.value = 'open' and previous_status in ('solved') and ur.role in ('agent', 'admin') and ur.name not in ('Jira Integration', 'Anilcan Durak') then 'agent'
            when t.value = 'open' and previous_status in ('hold', 'solved') and ur.name in ('Jira Integration', 'Anilcan Durak') then 'jira'
            when t.value = 'open' and previous_status in ('hold') and t.user_id = -1 and tth.tag = 'long_hold_exit' then 'long_on_hold'
            when t.value = 'open' and previous_status in ('hold') and t.user_id = -1 and tsh.tag = 'short_hold_exit' then 'short_on_hold'
        end as reopened_by,
        iff(reopened_by is not null, true, false) as was_reopened,
        tct.created_at,
       case
            when t.value = 'open' and (previous_status in ('new') or previous_status is null) then previous_status
            when t.value = 'open' and previous_status in ('hold', 'solved') and reopened_by is not null and date_trunc('hour', t.updated) = date_trunc('hour',tct.created_at) then 'reopened_in_first_hour'
            when t.value = 'open' and previous_status in ('hold', 'solved') and reopened_by is not null then 'reopened'
         end as new_status
    from
        {{ source('zendesk_support', 'ticket_field_history') }} as t
    left join {{ source('zendesk_support', 'user') }} as ur
            on t.user_id = ur.id
    left join tag_long_hold_exit as tth
            on tth.ticket_id = t.ticket_id
            and tth.updated = t.updated
    left join tag_short_hold_exit as tsh
            on tsh.ticket_id = t.ticket_id
            and tsh.updated = t.updated
    left join ticket_created_time as tct
            on tct.ticket_id = t.ticket_id
    where t.field_name = 'status'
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
),

base_conversation as (
        select
            tc.ticket_id,
            tc.created,
            case
                when tc.is_deel_agent = 'FALSE' then 'end-user'
                when tc.is_deel_agent = 'TRUE' then 'agent'
            end as role,
            row_number() over (partition by tc.ticket_id order by tc.created asc) as comment_sequence
        from
             {{ ref('zd_tickets_comment') }} as tc
        where tc.public = 'TRUE' --and tc.is_deel_agent = 'TRUE'
        union all
        select
            tchat.ticket_id,
            tchat.timestamp as created,
            tchat.actor_type as role,
            row_number() over (partition by tchat.ticket_id order by tchat.timestamp asc) as comment_sequence
        from
            {{ ref('zd_ticket_audit_event_history') }} as tchat
        where tchat.actor_type in ('agent', 'end-user') and tchat.type in ('ChatMessage', 'ChatFileAttachment')
),

 min_reply as (
    select
           b.ticket_id,
           tfh.updated,
           tfh.value,
           min(b.created) as response_time
    from base_conversation as b
    left join
        reopening_status as tfh
        on b.ticket_id = tfh.ticket_id
        and (b.created >= tfh.updated and b.created <= tfh.following_status_update)
    where tfh.value = 'open'
    and b.role = 'agent'
    group by 1, 2, 3
),

user_comment_reopen as (
    select
           b.ticket_id,
           tfh.updated,
           tfh.value,
           min(b.created) as user_comment_time
    from base_conversation as b
    left join
        reopening_status as tfh
        on b.ticket_id = tfh.ticket_id
        and (b.created >= (tfh.updated - interval '2 second') and b.created <= tfh.following_status_update)
    where tfh.value = 'open'
    and b.role = 'end-user'
    group by 1, 2, 3
),

assignment_time as (
    select
       tfh.ticket_id,
       tfh.field_name,
       tfh.updated,
       tfh.new_status,
       case
           when tfh.new_status = 'new' then tfh.updated
           else min(case when tfh2.field_name = 'assignee_id' and tfh2.value is not null then tfh2.updated end)
        end as initially_assigned
    from
    reopening_status as tfh
    left join {{ source('zendesk_support', 'ticket_field_history') }} as tfh2
        on tfh.ticket_id = tfh2.ticket_id
        and tfh.updated <= (tfh2.updated - interval '5 second')
    where tfh.new_status is not null
    group by 1, 2, 3, 4
    order by tfh.updated desc
),

side_convo_type as (
    select
        t.id,
        ti.custom_support_internal_help_request_type
    from
        {{ source('zendesk_support', 'ticket') }} as t
    left join {{ source('zendesk_support', 'ticket') }} as ti
        on t.custom_side_ticket_id = ti.id
    where ti.custom_support_internal_help_request_type is not null
    )

select
    t.ticket_id,
    coalesce(tcf.title, t.field_name)::string as field_name,
    t.updated,
    case
        when extract('minute', t.updated) >= 30 then time(date_trunc('hour', t.updated)) + interval '30 minute'
        else time(date_trunc('hour', t.updated))
    end as updated_half_interval,
    coalesce(t.value, tfo.name)::string as value,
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
    case
        when (sp.support_user_id is not null
            and t.user_id not in ('387334646758', '384010408438'))
            then 'Yes'
    end as is_support_l1_group,
    case
        when ca.new_status = 'reopened' and ca.reopened_by = 'end_user' and uc.user_comment_time is null then null
        else ca.new_status
    end as new_status,
    ca.previous_status,
    ca.following_status,
    ca.previous_user,
    ca.previous_user_name,
    ca.following_user as assigned_agent_id,
    ca.following_user_name as assigned_agent,
    ur2.support_team_lead as assigned_agent_team_lead,
    ur2.role as assigned_agent_role,
    ur2.pod_affiliation as assigned_agent_pod,
    ur2.user_age as assigned_agent_age,
    ur2.agent_cohort as assigned_agent_cohort,
    ur2.agent_cohort_starting_flag as agent_cohort_starting_flag,
    iff(t.updated > ur2.agent_cohort_starting_flag, true, false) as assigned_agent_cohort_flag,
    ur2.iana_time_zone as assigned_agent_timezone,
    case
        when (sp2.support_user_id is not null)
            then 'Yes'
    end as is_agent_support_l1_group,
    ca.was_reopened,
    ca.tag,
    case
        when ca.reopened_by = 'end_user' and uc.user_comment_time is null then null
        else ca.reopened_by
    end as reopened_by,
    ca.created_at,
    ca.time_handling,
    ca.previous_status_update,
    ca.following_status_update,
    uc.user_comment_time,
    mr.response_time,
    case
       when ca.new_status = 'new' then datediff(seconds, ca.created_at, coalesce(mr.response_time, ca.following_status_update))
       when ca.new_status in ('reopened_in_first_hour', 'reopened') then datediff(seconds, t.updated, coalesce(mr.response_time, ca.following_status_update))
    end as time_to_response_seconds,
    iff(agt.initially_assigned is null, t.updated, agt.initially_assigned) as assignment_time,
    datediff(seconds, coalesce(agt.initially_assigned, t.updated),coalesce(mr.response_time, ca.following_status_update)) as waiting_time_seconds,    ----time between assignment and response/status change
    case
        when ca.new_status = 'new' and riht.tagger_id is not null then true
    end as requested_internal_help,
    case
        when requested_internal_help = true then sct.custom_support_internal_help_request_type
    end as internal_help_request_type
from {{ source('zendesk_support', 'ticket_field_history') }} as t
    left join {{ source('zendesk_support', 'user') }} as ur
            on t.user_id = ur.id
    left join reopening_status as ca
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
    left join {{ ref('zd_users') }} as ur2
        on ca.following_user = ur2.id
    left join support_people as sp2
        on sp2.support_user_id = ca.following_user
    left join raw.zendesk_support."GROUP" as g
        on g.id::string = t.value::string
    left join min_reply as mr
        on mr.ticket_id = t.ticket_id
        and mr.updated = t.updated
        and mr.value = t.value
    left join user_comment_reopen as uc
        on uc.ticket_id = t.ticket_id
        and uc.updated = t.updated
        and uc.value = t.value
    left join assignment_time as agt
        on agt.ticket_id = t.ticket_id
        and agt.updated = t.updated
        and agt.new_status = ca.new_status
    left join requests_internal_help_tag as riht
        on riht.ticket_id = t.ticket_id
        and riht.tagger_id = ca.following_user
        and date_trunc(day, riht.updated) = date_trunc(day, t.updated)
    left join side_convo_type as sct
        on sct.id = t.ticket_id

