-- int_jira_deel__agent_issues_daily_activity.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['jira', 'daily']
) }}

/*
 Import CTEs below
 - base_jira_deel__issues to get the created date
 - int_jira_deel__slas to get the SLA metrics on an issue and the agent assigned at the time
 - stg_jira_deel__comment to get the comment metrics on an issue and the agent who left the comment
 - base_jira_deel__field_history to capture the slowly changing dimensions
    eg. status, assignee, team and timestamps for solved tickets
 */

with
issues_base as (
    select *
    from {{ ref('int_jira_deel__issues') }}
),

issue_link as (
    select *
    from {{ ref ('stg_jira_deel__issue_link') }}
),

slas as (
    select *
    from {{ ref('int_jira_deel__slas') }}
    where
        sla_category in ('first_response_time', 'total_processing_time', 'resolution_time')
        and is_sla_breached = true
),

events_history as (
    select
        *,
        lag(iff(event_category = 'Status', event_status_category, null)) ignore nulls
            over (partition by issue_id order by event_started_at) as previous_status_category,
        row_number()
            over (partition by issue_id, date_trunc('day', event_started_at) order by event_started_at desc, unique_pk_id asc)
            as daily_activity_order_desc
    from {{ ref('int_jira_deel__events_history') }}

    where event_category in ('Assignee', 'Status', 'Handling')
),

issue_comments as (
    select *
    from {{ ref('stg_jira_deel__comment') }}
),

date_spine as (
    select *
    from {{ ref('int_date') }}
    where date <= current_date
),

issue_status_history as ( -- calculates some window functions on a subset of the field history (status changes)
    select
        *,
        -- assigns asc/desc order of activity for a field value eg indicates the 1st,2nd,3rd etc time that a issue was solved
        -- desc one partitions by previous status category to find the last date that the status was changed to Done
        row_number() over (partition by issue_id, event_status_category order by event_started_at asc) as status_category_order_asc,
        row_number()
            over (partition by issue_id, event_status_category, previous_status_category order by event_started_at desc)
            as status_category_order_desc,
        -- looks for the next not 'Done' status on an issue. If there are no not 'Done' statuses in future, returns null
        lead(iff(event_status_category = 'Done', null, event_starting_value_name)) ignore nulls
            over (partition by issue_id order by event_started_at) as next_non_done_field_value
    from
        events_history

    where event_category = 'Status'
),

issue_sla_count as ( -- aggregates SLA breach count on a issue x assignee x day level
    select
        issue_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(sla_breach_assignee_id, 'no_user_attributed') as sla_breach_assignee_id,
        date_trunc('day', sla_breached_at) as sla_breach_date,
        count(iff(sla_category = 'first_response_time', true, null)) as first_reply_breach_count,
        count(iff(sla_category = 'response_time', true, null)) as reply_breach_count,
        count(iff(sla_category = 'total_resolution_time', true, null)) as resolution_time_breach_count,
        count(iff(sla_category = 'total_processing_time', true, null)) as processing_time_breach_count
    from
        slas
    group by 1, 2, 3
),

resolved_issues as ( -- aggregates resolved issue counts and flags on a issue x assignee x day level
    select
        issue_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(event_assigned_user_id, 'no_user_attributed') as assigned_user_id,
        date_trunc('day', event_started_at) as resolved_date,
        boolor_agg(status_category_order_asc = 1) as was_first_resolved_by_agent, -- first time the issue was solved
        boolor_agg(status_category_order_desc = 1 and previous_status_category != 'Done') as was_finally_resolved_by_agent, -- last time the issue was solved
        count(status_category_order_asc is not null) as times_resolved_by_agent
    from
        issue_status_history

    where event_status_category = 'Done'

    group by all
),

issue_comment_count as (
    select
        issue_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(author_id, 'no_user_attributed') as commenter_user_id,
        date_trunc('day', created) as comment_created_date,
        count(iff(is_public = true, id, null)) as count_public_comments,
        count(iff(is_public = false, id, null)) as count_internal_comments
    from
        issue_comments
    group by all
),

assigned_users as (-- aggregates issue assignments x assignee x date
    select
        issue_id,
        event_assigned_user_id as assigned_user_id,
        date_trunc('day', event_started_at) as assigned_date,
        count(case when event_category = 'Assignee' then 1 end) as times_assigned_to_agent,
        count(case when event_category = 'Handling' then 1 end) as times_handled_by_agent
    from
        events_history

    where
        event_category in ('Assignee', 'Handling')

    group by 1, 2, 3
),

escalations as (
    select
        issue_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(assigned_user_id, 'no_user_attributed') as assigned_user_id,
        date_trunc('day', field_updated_at) as first_escalated_date
    from {{ ref('base_jira_deel__field_history') }} -- will update this to events history when tackling escalations
    where field_value_name = 'Escalated' or field_name = 'Escalated to'
    qualify
        row_number() over (partition by issue_id order by field_updated_at asc) = 1
),

linked_oshd_issues as ( -- get the linked issues that are in the OSHD project and aggregate the what_is_lacking_escalation_reason field
    select
        issues_base.issue_id as issue_id,
        array_agg(distinct linked_issues.what_is_lacking_escalation_reason) as what_is_lacking_escalation_reasons
    from
        issues_base
        left join -- join with issue_link to get the linked issues
            issue_link
            on
                issues_base.issue_id = issue_link.issue_id
        left join -- join with issues again to get the linked issues details
            issues_base as linked_issues
            on
                issue_link.related_issue_id = linked_issues.issue_id
                and linked_issues.project_key = 'OSHD'
    group by
        1
),

issues as ( -- gets some basic information about the issue, including the start and end date
    select
        issues_base.issue_id,
        date_trunc('day', issues_base.created_at) as created_date,
        date_trunc('day', issues_base.resolved_at) as resolved_date,
        created_date as custom_start_date,
        coalesce(resolved_date, current_date) as custom_end_date,
        customfield_10089_satisfaction_rating as csat_score,
        satisfaction_rating_agent_user_id as csat_user_id,
        customfield_10090_satisfaction_rating_date as csat_date
    from
        issues_base
),

last_daily_updates as ( -- gets the state of the issue at the end of the day including status, group and assignee
    select
        issue_id,
        date_trunc('day', event_started_at) as valid_from_date,
        lead(event_started_at) over (partition by issue_id order by event_started_at asc) as valid_to,
        coalesce(dateadd(day, -1, date_trunc('day', valid_to)), current_date) as valid_to_date,
        event_status as issue_status,
        event_status_category as issue_status_category,
        event_assigned_team as assigned_team_name,
        event_assignee as assigned_user_name,
        event_assigned_user_id as assigned_user_id,
        event_ops_sd_subcategory as ops_sd_subcategory

    from
        events_history
    where daily_activity_order_desc = 1 -- filters for the last activity to happen on the issue on a day (one row per issue per day)

),

issue_activity_joined as ( -- creates an issue x user x date spine for the days that an "action" happened
    select
        issue_id,
        assigned_user_id as user_id,
        resolved_date as date
    from
        resolved_issues
    union distinct -- using union instead of union all as we want the unique combinations of issue, user and date
    select
        issue_id,
        sla_breach_assignee_id as user_id,
        sla_breach_date as date
    from
        issue_sla_count
    union distinct
    select
        issue_id,
        assigned_user_id as user_id,
        first_escalated_date as date
    from
        escalations
    union distinct
    select
        issue_id,
        commenter_user_id as user_id,
        comment_created_date as date
    from
        issue_comment_count
    union distinct
    select
        issue_id,
        assigned_user_id as user_id,
        assigned_date as date
    from
        assigned_users
    union distinct
    select
        issue_id,
        csat_user_id as user_id,
        csat_date as date
    from
        issues
    where csat_score is not null
),

final as (
    select

        -- Primary ID
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 'i.issue_id', 'ia.user_id']) }} as unique_key,

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 'i.issue_id']) }} as issue_day_key,
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 'ia.user_id']) }} as agent_day_key,
        i.issue_id,
        coalesce(ia.user_id, 'no_user_attributed') as agent_user_id,
        daily_update.assigned_user_id as eod_assigned_agent_id,

        -- Strings
        daily_update.issue_status as eod_status,
        daily_update.assigned_user_name as eod_assigned_agent_name,
        daily_update.assigned_team_name as eod_assigned_team_name,
        daily_update.issue_status_category as eod_status_category,
        daily_update.ops_sd_subcategory as eod_ops_sd_subcategory,
        linked_oshd_issues.what_is_lacking_escalation_reasons as linked_oshd_what_is_lacking_escalation_reasons,

        -- Dates
        date_spine.date as d_date,

        -- Numerics
        date_spine.day as d_day_number,
        datediff('days', i.created_date, date_spine.date) as days_since_created,
        coalesce(sla.first_reply_breach_count, 0) as first_reply_breach_count_by_agent,
        coalesce(sla.reply_breach_count, 0) as reply_breach_count_by_agent,
        coalesce(sla.resolution_time_breach_count, 0) as resolution_time_breach_count_by_agent,
        coalesce(sla.processing_time_breach_count, 0) as processing_time_breach_count_by_agent,
        coalesce(resolved.times_resolved_by_agent, 0) as times_resolved_by_agent,
        coalesce(comments.count_public_comments, 0) as public_comment_count_by_agent,
        coalesce(comments.count_internal_comments, 0) as internal_comment_count_by_agent,
        coalesce(assigned.times_assigned_to_agent, 0) as times_assigned_to_agent,
        coalesce(assigned.times_handled_by_agent, 0) as times_handled_by_agent,
        iff(
            i.csat_date = date_spine.date and i.csat_user_id = ia.user_id,
            i.csat_score, null
        ) as issue_csat_score_for_agent,

        -- Booleans
        (i.created_date = date_spine.date) as is_issue_created,
        coalesce(resolved.was_first_resolved_by_agent, false) as was_first_resolved_by_agent,
        coalesce(resolved.was_finally_resolved_by_agent, false) as was_finally_resolved_by_agent,
        iff(
            escalations.first_escalated_date = date_spine.date and escalations.assigned_user_id = ia.user_id,
            true, false
        ) as is_first_escalated_by_agent

        -- Semi-structured data


    from
        date_spine
        -- ensures that issue ids are only joined on the days between the start and end date
        left join issues as i
            on date_spine.date between date(i.custom_start_date) and date(i.custom_end_date)
        -- joins the user ids onto the issues on the days when an activity for that user has happened
        left join issue_activity_joined as ia
            on
                i.issue_id = ia.issue_id
                and date_spine.date = ia.date
        -- joins SLA breach count for each issue x user on the day that it happened
        left join issue_sla_count as sla
            on
                i.issue_id = sla.issue_id
                and date_spine.date = sla.sla_breach_date
                and ia.user_id = sla.sla_breach_assignee_id
        -- joins solved issues count for each issue x user on the day that it happened
        left join resolved_issues as resolved
            on
                i.issue_id = resolved.issue_id
                and date_spine.date = resolved.resolved_date
                and ia.user_id = resolved.assigned_user_id
        -- joins comment count for each issue x user on the day that it happened
        left join issue_comment_count as comments
            on
                i.issue_id = comments.issue_id
                and date_spine.date = comments.comment_created_date
                and ia.user_id = comments.commenter_user_id
        -- joins escalation details each issue x user on the day that it happened
        left join escalations as escalations
            on
                i.issue_id = escalations.issue_id
                and date_spine.date = escalations.first_escalated_date
                and ia.user_id = escalations.assigned_user_id
        -- joins assignment details each issue x user on the day that it happened
        left join assigned_users as assigned
            on
                i.issue_id = assigned.issue_id
                and date_spine.date = assigned.assigned_date
                and ia.user_id = assigned.assigned_user_id
        -- joins the issue state EOD for each day that its active (between the valid from and valid to dates)
        left join last_daily_updates as daily_update
            on
                i.issue_id = daily_update.issue_id
                and date_spine.date between date(daily_update.valid_from_date) and date(daily_update.valid_to_date)
        -- join linked_oshd_issues
        left join linked_oshd_issues as linked_oshd_issues
            on
                i.issue_id = linked_oshd_issues.issue_id

    where i.issue_id is not null
)

select *
from final
