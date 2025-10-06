-- int_jira_deel__events_history.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['jira']
) }}

with changelogs as (
    select *
    from {{ ref('base_jira_deel__field_history') }}
    where
        field_name in ('Status', 'Assignee', 'Number of Questions Processed', 'Escalate to')
),

issues as (
    select *
    from
        {{ ref('int_jira_deel__issues') }}
),

comments as (
    select *
    from {{ ref('stg_jira_deel__comment') }}
),

regular_events as (
    select
        changelogs.issue_id,
        changelogs.field_name as event_category,
        changelogs.assigned_user_id as event_assigned_user_id,
        changelogs.author_name,
        changelogs.field_updated_at as event_started_at,
        lead(changelogs.field_updated_at)
            over (partition by changelogs.issue_id, changelogs.field_name order by changelogs.field_updated_at asc) as event_ended_at,
        changelogs.field_name as event_name,
        changelogs.field_value_raw as event_value,
        changelogs.field_value_name as event_value_name,
        lead(changelogs.field_name)
            over (partition by changelogs.issue_id, changelogs.field_name order by changelogs.field_updated_at asc) as following_event_name,
        lead(changelogs.field_value_raw)
            over (partition by changelogs.issue_id order by changelogs.field_updated_at asc) as following_event_value,
        lead(changelogs.field_value_name)
            over (partition by changelogs.issue_id, changelogs.field_name order by changelogs.field_updated_at asc) as following_event_value_name,
        changelogs.issue_status as event_status,
        changelogs.issue_status_category as event_status_category,
        changelogs.assigned_user_name as event_assignee,
        changelogs.assigned_team_name as event_assigned_team,
        changelogs.issue_type as event_issue_type,
        changelogs.ops_sd_subcategory as event_ops_sd_subcategory

    from
        changelogs as changelogs
),

custom_events as (
    select
        changelogs.issue_id,
        'Handling' as event_category,
        changelogs.assigned_user_id as event_assigned_user_id,
        changelogs.author_name,
        changelogs.field_updated_at as event_started_at,
        lead(changelogs.field_updated_at)
            over (partition by changelogs.issue_id order by changelogs.field_updated_at asc) as event_ended_at,
        changelogs.field_name as event_name,
        changelogs.field_value_raw as event_value,
        changelogs.field_value_name as event_value_name,
        lead(changelogs.field_name)
            over (partition by changelogs.issue_id order by changelogs.field_updated_at asc) as following_event_name,
        lead(changelogs.field_value_raw)
            over (partition by changelogs.issue_id order by changelogs.field_updated_at asc) as following_event_value,
        lead(changelogs.field_value_name)
            over (partition by changelogs.issue_id order by changelogs.field_updated_at asc) as following_event_value_name,
        changelogs.issue_status as event_status,
        changelogs.issue_status_category as event_status_category,
        changelogs.assigned_user_name as event_assignee,
        changelogs.assigned_team_name as event_assigned_team,
        changelogs.issue_type as event_issue_type,
        changelogs.ops_sd_subcategory as event_ops_sd_subcategory

    from
        changelogs as changelogs
    where changelogs.field_name in ('Status', 'Assignee')
),

merging_events as (

    select *
    from
        regular_events
    where event_value_name is not null

    union all

    select *
    from
        custom_events
    where event_value_name is not null

),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['m.issue_id', 'm.event_category', 'm.event_started_at',
            'm.event_ended_at', 'm.event_name', 'm.following_event_name']) }} as unique_pk_id,
        m.issue_id,
        m.event_assigned_user_id,
        ji.issue_key,

        -- Strings
        m.event_category,
        m.author_name,
        m.event_name as event_starting_name,
        m.event_value as event_starting_value_raw,
        m.event_value_name as event_starting_value_name,
        m.following_event_name as event_ending_name,
        m.following_event_value as event_ending_value_raw,
        m.following_event_value_name as event_ending_value_name,
        m.event_status,
        m.event_assignee,
        m.event_status_category,
        m.event_assigned_team,
        m.event_issue_type,
        m.event_ops_sd_subcategory,

        -- Booleans

        -- Dates

        -- Timestamps
        m.event_started_at,
        coalesce(m.event_ended_at, ji.resolved_at, current_timestamp) as event_ended_at,

        min(co.created) as response_time_at,

        -- Numerics
        timestampdiff('seconds', m.event_started_at, coalesce(m.event_ended_at, ji.resolved_at, current_timestamp)) as event_duration_in_seconds,
        iff(
            timestampdiff('seconds', m.event_started_at, response_time_at) < 0, 0,
            timestampdiff('seconds', m.event_started_at, response_time_at)
        ) as response_time_in_seconds

        -- Semi-structured data

    from
        merging_events as m
        left join issues as ji
            on m.issue_id = ji.issue_id
        left join comments as co
            on
                m.issue_id = co.issue_id
                and (
                    co.created >= (m.event_started_at - interval '1 minute')
                    and m.event_ended_at >= co.created
                )
    where
        -- remove all events that happened after the issue is resolved
        (m.event_started_at <= (ji.resolved_at + interval '1 minute')) or ji.resolved_at is null
    group by all
)

select
    *,
    rank() over (partition by issue_id, event_category order by event_ended_at asc) as event_category_activity_sequence_order_asc,
    rank() over (partition by issue_id, event_category order by event_ended_at desc) as event_category_activity_sequence_order_desc,
    iff(event_category_activity_sequence_order_asc = 1, true, false) as is_event_category_first_activity,
    iff(event_category_activity_sequence_order_desc = 1, true, false) as is_event_category_last_activity
from
    final
