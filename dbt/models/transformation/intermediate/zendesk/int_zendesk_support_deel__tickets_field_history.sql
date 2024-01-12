--int_zendesk_support_deel__tickets_field_history.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with ticket_field_history as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_field_history') }}
),

ticket_tag_history as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_tag_history') }}
),

zd_users as (
    select *
    from {{ ref('stg_zendesk_support_deel__users') }}
),

groups_member as (
    select *
    from {{ ref('stg_zendesk_support_deel__groups_members') }}
),

base_conversation as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }}
),

zd_tickets as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets') }}
),

tag_long_hold_exit as (
    select
        t.tag,
        t.is_tagged,
        t.ticket_id,
        t.updated
    from ticket_tag_history as t
    where
        t.tag = 'long_hold_exit'  -- only implemented starting Jan22
        and t.is_tagged = 'TRUE'
),

tag_short_hold_exit as (
    select
        t.tag,
        t.is_tagged,
        t.ticket_id,
        t.updated
    from ticket_tag_history as t
    where
        t.tag = 'short_hold_exit' -- only implemented starting Jan22
        and t.is_tagged = 'TRUE'
),

requests_internal_help_tag as (
    select
        t.ticket_id,
        t.user_id as tagger_id,
        t.updated
    from ticket_tag_history as t
    where
        t.tag ilike '%internal_help%' -- cause has multiple tags that start like this
        and t.is_tagged = true
        and t.user_id != 387334646758
    qualify row_number() over (partition by t.ticket_id order by t.updated asc) = 1 -- only care about first tag, that repeats in each automation trigger
),

ticket_created_time as (
    select
        t.ticket_id,
        t.updated as created_at
    from ticket_field_history as t
    where
        t.field_name = 'status'
        and t.value is not null
        and t.value != ''
    qualify row_number() over (partition by t.ticket_id order by t.updated asc) = 1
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
            when
                t.value = 'open' and previous_status in ('hold') and (ur.role = 'end-user' or t.user_id = -1) and tth.tag is null and tsh.tag is null
                then 'end_user'
            when
                t.value = 'open'
                and previous_status in ('solved')
                and ur.role in ('agent', 'admin')
                and t.user_id not in ('384010408438', '384005931138', '4957301690897', '9663047298449')
                then 'agent'
            when
                t.value = 'open'
                and previous_status in ('hold', 'solved')
                and t.user_id in ('384010408438', '384005931138', '4957301690897', '9663047298449')
                then 'jira'
            when t.value = 'open' and previous_status in ('hold') and t.user_id = -1 and tth.tag = 'long_hold_exit' then 'long_on_hold'
            when t.value = 'open' and previous_status in ('hold') and t.user_id = -1 and tsh.tag = 'short_hold_exit' then 'short_on_hold'
        end as reopened_by,
        iff(reopened_by is not null, true, false) as was_reopened,
        tct.created_at,
        case
            when t.value = 'open' and (previous_status in ('new') or previous_status is null) then previous_status
            when
                t.value = 'open'
                and previous_status in ('hold', 'solved')
                and reopened_by is not null
                and date_trunc('hour', t.updated) = date_trunc('hour', tct.created_at)
                then 'reopened_in_first_hour'
            when t.value = 'open' and previous_status in ('hold', 'solved') and reopened_by is not null then 'reopened'
        end as new_status
    from
        ticket_field_history as t
        left join zd_users as ur
            on t.user_id = ur.user_id
        left join tag_long_hold_exit as tth
            on
                t.ticket_id = tth.ticket_id
                and t.updated = tth.updated
        left join tag_short_hold_exit as tsh
            on
                t.ticket_id = tsh.ticket_id
                and t.updated = tsh.updated
        left join ticket_created_time as tct
            on t.ticket_id = tct.ticket_id
    where t.field_name = 'status'
),

support_people as (
    select distinct grm.user_id as support_user_id
    from
        groups_member as grm
    where grm.group_id in ('360007931978')
),

is_update_active as (
    select
        t.ticket_id,
        t.field_name,
        max(t.updated) as last_field_update
    from ticket_field_history as t
    group by 1, 2
),

agent_lead as ( -- to be replaced
    select
        u.user_id,
        u.support_team_lead
    from zd_users as u
    where u.role = 'agent'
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
            on
                b.ticket_id = tfh.ticket_id
                and (b.created >= (tfh.updated - interval '2 second') and b.created <= tfh.following_status_update)
    where
        tfh.value = 'open'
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
            on
                b.ticket_id = tfh.ticket_id
                and (b.created >= (tfh.updated - interval '2 second') and b.created <= tfh.following_status_update)
    where
        tfh.value = 'open'
        and b.role = 'end-user'
    group by 1, 2, 3
),

assignment_time as (
    select
        reop_st.ticket_id,
        reop_st.field_name,
        reop_st.updated,
        reop_st.new_status,
        case
            when reop_st.new_status = 'new' then reop_st.updated
            else min(case when fi_his.field_name = 'assignee_id' and fi_his.value is not null then fi_his.updated end)
        end as initially_assigned
    from
        reopening_status as reop_st
        left join ticket_field_history as fi_his
            on
                reop_st.ticket_id = fi_his.ticket_id
                and reop_st.updated <= (fi_his.updated - interval '5 second')
    where reop_st.new_status is not null
    group by reop_st.ticket_id, reop_st.field_name, reop_st.updated, reop_st.new_status --noqa: AM06
    order by reop_st.updated desc--noqa: AM06
),

side_convo_type as ( --- TO BE REPLACED by int_tickets o en mart
    select
        t.ticket_id,
        ti.custom_support_internal_help_request_type
    from
        zd_tickets as t
        left join zd_tickets as ti
            on t.custom_side_ticket_id = ti.ticket_id
    where ti.custom_support_internal_help_request_type is not null
),

last_daily_status as (
    select
        t.ticket_id,
        t.updated as date_status,
        --t.created_at,
        --datediff('days', t.created_at, t.updated) as days_since_created,
        t.value as last_daily_status
    from
        ticket_field_history as t
    where t.field_name = 'status'
    qualify row_number() over (partition by t.ticket_id, date_trunc('day', t.updated) order by t.updated desc) = 1
)

select
    t.ticket_id,
    coalesce(tcf.title, t.field_name)::string as field_name,
    t.updated,
    coalesce(t.value, tfo.name)::string as value,
    iff(extract('minute', t.updated) >= 30, time(date_trunc('hour', t.updated)) + interval '30 minute', time(date_trunc('hour', t.updated)))
        as updated_half_interval,
    iff(iua.last_field_update is not null, 'Yes', 'No') as is_update_active,
    t.user_id,
    ur.name as user_name,
    ur.role as user_role,
    al.support_team_lead,
    g.name as group_name,
    g.group_category as group_category,
    case when g.name is not null then t.updated end as group_updated_at,
    last_value(iff(t.field_name = 'assignee_id', t.value, null) ignore nulls)
        over (partition by t.ticket_id order by t.updated, t.value rows between unbounded preceding and current row)
        as agent_assigned_id,
    last_value(group_name ignore nulls)
        over (partition by t.ticket_id order by t.updated, group_name rows between unbounded preceding and current row)
        as group_assigned,
    last_value(group_category ignore nulls)
        over (partition by t.ticket_id order by t.updated, group_category rows between unbounded preceding and current row)
        as group_assigned_category,
    iff(sp.support_user_id is not null and t.user_id not in ('387334646758', '384010408438'), 'Yes', null) as is_support_l1_group,
    iff(sp2.support_user_id is not null, 'Yes', null) as is_agent_support_l1_group,
    --iff(ca.new_status = 'reopened' and ca.reopened_by = 'end_user' and uc.user_comment_time is null, null, ca.new_status) as new_status,
    case
        when
            ca.new_status = 'reopened'
            and ca.reopened_by = 'end_user'
            and uc.user_comment_time is null
            or group_assigned_category not in ('L1 Support', 'L2 Support') then null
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
    zdt.custom_country,
    ca.was_reopened,
    ca.tag,
    --iff(ca.reopened_by = 'end_user' and uc.user_comment_time is null, null, ca.reopened_by) as reopened_by,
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
        when
            ca.new_status in ('reopened_in_first_hour', 'reopened')
            then datediff(seconds, t.updated, coalesce(mr.response_time, ca.following_status_update))
    end as time_to_response_seconds,
    iff(agt.initially_assigned is null, t.updated, agt.initially_assigned) as assignment_time,
    datediff(seconds, coalesce(agt.initially_assigned, t.updated), coalesce(mr.response_time, ca.following_status_update)) as waiting_time_seconds,    ----time between assignment and response/status change
    datediff(seconds, coalesce(agt.initially_assigned, t.updated), ca.following_status_update) as time_from_assignment_to_status_change_seconds,    ----time between assignment and status change
    iff(ca.new_status = 'new' and riht.tagger_id is not null, true, null) as requested_internal_help, --null so that matches current in prod, we can fix later
    iff(requested_internal_help = true, sct.custom_support_internal_help_request_type, null) as internal_help_request_type,
    iff(t.field_name = '360026775198', t.value, null) as root_cause,
    iff(t.field_name = '1900004961013', t.value, null) as deel_advance_root_cause, -- to be reviewed if we can delete
    iff(lds.last_daily_status is not null, 'Yes', null) as is_last_daily_status,
    iff(lds.last_daily_status is not null, datediff('days', ca.created_at, t.updated), null) as days_since_created

from ticket_field_history as t
    left join zd_users as ur
        on t.user_id = ur.user_id
    left join reopening_status as ca
        on
            t.ticket_id = ca.ticket_id
            and t.field_name = ca.field_name
            and t.updated = ca.updated
    left join support_people as sp
        on ur.user_id = sp.support_user_id
    left join {{ ref('stg_zendesk_support_deel__tickets_custom_fields') }} as tcf
        on t.field_name::string = tcf.custom_field_id::string
    left join {{ ref('stg_zendesk_support_deel__tickets_field_option') }} as tfo
        on t.value::string = tfo.value::string
    left join is_update_active as iua
        on
            t.ticket_id = iua.ticket_id
            and t.field_name = iua.field_name
            and t.updated = iua.last_field_update
    left join agent_lead as al
        on t.user_id = al.user_id
    left join agent_lead as al2
        on ca.following_user = al2.user_id
    left join zd_users as ur2
        on ca.following_user = ur2.user_id
    left join support_people as sp2
        on ca.following_user = sp2.support_user_id
    left join {{ ref('stg_zendesk_support_deel__groups') }} as g
        on g.group_id::string = t.value::string
    left join min_reply as mr
        on
            t.ticket_id = mr.ticket_id
            and t.updated = mr.updated
            and t.value = mr.value
    left join user_comment_reopen as uc
        on
            t.ticket_id = uc.ticket_id
            and t.updated = uc.updated
            and t.value = uc.value
    left join assignment_time as agt
        on
            t.ticket_id = agt.ticket_id
            and t.updated = agt.updated
            and ca.new_status = agt.new_status
    left join requests_internal_help_tag as riht
        on
            t.ticket_id = riht.ticket_id
            and ca.following_user = riht.tagger_id
            and date_trunc(day, riht.updated) = date_trunc(day, t.updated)
    left join side_convo_type as sct
        on t.ticket_id = sct.ticket_id
    left join zd_tickets as zdt
        on t.ticket_id = zdt.ticket_id
    left join last_daily_status as lds
        on
            t.ticket_id = lds.ticket_id
            and t.updated = lds.date_status









-- IDs


-- Strings


-- Numerics


-- Booleans


-- Dates


-- Timestamps


-- Semi-structured data
