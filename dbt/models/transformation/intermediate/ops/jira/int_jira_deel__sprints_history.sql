-- int_jira_deel__sprints_history.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['jira']
) }}

with issues as (
    select *
    from {{ ref('base_jira_deel__issues') }}
),

multiselect_sprints as (
    select *
    from {{ ref('stg_jira_deel__issue_multiselect_history') }}
    where
        lower(field_id) in ('customfield_10020')  -- represents the Sprint field in jira
        and is_active = true -- has to be still present when jira task opened
),

sprints as (
    select *
    from {{ ref('stg_jira_deel__sprint') }}
    where
        start_date is not null
),

sprint_field_history as (
    select

        -- IDs
        issues.issue_id,
        sprint.sprint_id as sprint_id,

        -- Strings
        issues.issue_type,
        issues.priority,
        issues.project_name,
        issues.issue_key,
        coalesce(
            try_to_number(split_part(replace(sprint.name, 'Sprint '), ' ', 1)),
            try_to_number(split_part(replace(sprint.name, 'Sprint '), ' ', 2)),
            try_to_number(split_part(replace(sprint.name, 'CON'), ' ', 1)),
            try_to_number(split_part(replace(sprint.name, 'CON '), ' ', 1)),
            try_to_number(split_part(replace(sprint.name, '[Pay Outs] Sprint '), ' ', 1))
        ) as sprint_name,
        sprint.goal as sprint_goal,
        iff(
            current_date() between sprint.start_date and sprint.complete_date,
            'Current sprint', sprint_name::text
        ) as sprint_name_or_current,
        case
            when issues.resolved_at between sprint.start_date and sprint.complete_date
                then 'Closed'
        end as issue_sprint_status_closed,
        case
            -- opened before sprint start and still open
            when (
                issues.created_at <= sprint.start_date
                and issues.resolved_at is null
                and current_date() > sprint.start_date
            )
                then 'Open'
            --  opened before sprint start and resolved in the next sprint
            when (
                issues.created_at <= sprint.start_date
                and issues.resolved_at >= sprint.start_date
                and issues.resolved_at >= sprint.complete_date
            )
                then 'Open'
            -- opened in a sprint, but resolved in next sprint
            when (
                issues.created_at between sprint.start_date and sprint.complete_date
                and issues.resolved_at >= sprint.complete_date
            )
                then 'Open'
        end as issue_sprint_status_open,
        case
            when issues.created_at between sprint.start_date and sprint.complete_date
                then 'Created'
        end as issue_sprint_status_created,

        -- Numerics
        max(case when sprint.start_date is not null and sprint.start_date < current_date then sprint_name end) over () as max_sprint,
        max_sprint - sprint_name as diff_to_newest_sprint,

        -- Booleans
        coalesce(
            issues.first_sprint_added_time between
            timeadd(hour, 1, sprint.start_date) and sprint.complete_date, false
        ) as issue_added_during_sprint,
        iff(sprint_name = max_sprint, true, false) as is_last_sprint,

        -- Dates

        -- Timestamps
        issues.created_at,
        issues.resolved_at,
        issues.first_sprint_added_time,
        sprint.start_date as sprint_start_date,
        sprint.end_date as sprint_end_date,
        sprint.complete_date as sprint_complete_date

        -- Semi-structured data


    from
        issues as issues -- noqa: PRS
        inner join multiselect_sprints as multiselect
            on issues.issue_id = multiselect.issue_id
        inner join sprints as sprint
            on sprint.sprint_id = try_to_number(multiselect.value)
)

select distinct
    {{ dbt_utils.generate_surrogate_key(['issue_id', 'sprint_id']) }} as sprint_history_pk_id,
    *
from
    sprint_field_history
order by issue_id asc, sprint_name desc
