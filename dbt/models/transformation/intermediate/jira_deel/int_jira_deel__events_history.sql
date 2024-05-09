-- int_jira_deel__events_history.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

with changelogs as (
    select
        changelogs.*,
        last_value(iff(changelogs.field_name = 'Status', changelogs.field_value_name, null) ignore nulls)
            over (
                partition by changelogs.issue_id order by changelogs.field_updated_at, changelogs.field_value_name
                rows between unbounded preceding and current row
            )
            as event_status,
        last_value(iff(changelogs.field_name = 'Assignee', changelogs.field_value_name, null) ignore nulls)
            over (
                partition by changelogs.issue_id order by changelogs.field_updated_at, changelogs.field_value_name
                rows between unbounded preceding and current row
            )
            as event_assignee
    from {{ ref('base_jira_deel__field_history') }} as changelogs
    where changelogs.field_name in ('Status', 'Assignee', 'Number of Questions Processed')
),

issues as (
    select
        issues.issue_id,
        iff(status_category.name = 'Done', coalesce(issues.resolved, issues.status_category_changed), issues.resolved) as resolved_at
    from
        {{ ref('stg_jira_deel__issue') }} as issues
        left join {{ ref('stg_jira_deel__status') }} as status
            on issues.status = status.id
        left join {{ ref('stg_jira_deel__status_category') }} as status_category
            on status.status_category_id = status_category.id
    where issues._fivetran_deleted = false
),

comments as (
    select *
    from {{ ref('stg_jira_deel__comment') }}
),

regular_events as (
    select
        changelogs.issue_id,
        changelogs.field_name as event_category,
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
        changelogs.event_status,
        changelogs.event_assignee

    from
        changelogs as changelogs
),

custom_events as (
    select
        changelogs.issue_id,
        'Handling' as event_category,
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
        changelogs.event_status,
        changelogs.event_assignee

    from
        changelogs as changelogs
    where changelogs.field_name in ('Status', 'Assignee')
),

merging_events as (

    select
        *,
        rank() over (partition by issue_id, event_category order by event_ended_at asc) as event_category_activity_sequence_order_asc,
        rank() over (partition by issue_id, event_category order by event_ended_at desc) as event_category_activity_sequence_order_desc
    from
        regular_events
    where event_value_name is not null

    union all

    select
        *,
        rank() over (partition by issue_id order by event_ended_at asc) as event_category_activity_sequence_order_asc,
        rank() over (partition by issue_id order by event_ended_at desc) as event_category_activity_sequence_order_desc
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

        -- Numerics
        m.event_category_activity_sequence_order_asc as event_category_activity_sequence_order,

        -- Booleans
        iff(m.event_category_activity_sequence_order_asc = 1, true, false) as is_event_category_first_activity,
        iff(m.event_category_activity_sequence_order_desc = 1, true, false) as is_event_category_last_activity,

        -- Dates

        -- Timestamps
        m.event_started_at,
        coalesce(m.event_ended_at, ji.resolved_at, current_timestamp) as event_ended_at,

        min(co.created) as response_time_at,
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
        (
            m.event_name not in ('Status', 'Handling')
            or (m.event_name in ('Status', 'Handling') and m.following_event_value_name is not null and m.event_ended_at is not null)
        )
        and (m.event_started_at <= (ji.resolved_at + interval '1 minute')) or ji.resolved_at is null
    {{ dbt_utils.group_by(n=17) }}
)

select *
from
    final
