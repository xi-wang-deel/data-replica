-- int_jira_deel__sprints_history.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

with sprint_field_history as (
    select
        issues.issue_id as issue_id,
        sprint.sprint_id as sprint_id,
        sprint.start_date as sprint_start_date,
        sprint.end_date as sprint_end_date,
        sprint.complete_date as sprint_complete_date,
        coalesce(
            try_to_number(split_part(replace(sprint.name, 'Sprint '), ' ', 1)),
            try_to_number(split_part(replace(sprint.name, 'Sprint '), ' ', 2)),
            try_to_number(split_part(replace(sprint.name, 'CON'), ' ', 1)),
            try_to_number(split_part(replace(sprint.name, 'CON '), ' ', 1)),
            try_to_number(split_part(replace(sprint.name, '[Pay Outs] Sprint '), ' ', 1))
        ) as sprint_name,
        sprint.goal as sprint_goal,
        max(case when sprint.start_date is not null and sprint.start_date < current_date then sprint_name end) over () as max_sprint,
        iff(sprint_name = max_sprint, true, false) as is_last_sprint,
        max_sprint - sprint_name as diff_to_newest_sprint
    from
        {{ ref('stg_jira_deel__issue') }} as issues -- noqa: PRS
        inner join {{ ref('stg_jira_deel__issue_multiselect_history') }} as multiselect
            on issues.issue_id = multiselect.issue_id
        inner join {{ ref('stg_jira_deel__sprint') }} as sprint
            on sprint.sprint_id = try_to_number(multiselect.value)
    where
        issues._fivetran_deleted = false
        and lower(multiselect.field_id) in ('customfield_10020')  -- represents the Sprint field in jira
        and multiselect.is_active = true -- has to be still present when jira task opened
        and sprint.start_date is not null
),

issue_last_status_in_sprint as (
    select
        sprint_h.issue_id,
        sprint_h.sprint_id,
        sprint_h.sprint_start_date,
        sprint_h.sprint_end_date,
        sprint_h.sprint_complete_date,
        sprint_h.sprint_name,
        iff(
            current_date() between sprint_h.sprint_start_date and sprint_h.sprint_complete_date,
            'Current sprint', sprint_h.sprint_name::text
        ) as sprint_name_or_current,
        sprint_h.sprint_goal,
        sprint_h.max_sprint,
        sprint_h.is_last_sprint,
        sprint_h.diff_to_newest_sprint,
        issues.created_at,
        issues.resolved_at,
        issues.issue_type,
        issues.priority,
        issues.project_name,
        issues.issue_key,
        case
            when issues.resolved_at between sprint_h.sprint_start_date and sprint_h.sprint_complete_date
                then 'Closed'
        end as issue_sprint_status_closed,
        case
            -- opened before sprint start and still open
            when (
                issues.created_at <= sprint_h.sprint_start_date
                and issues.resolved_at is null
                and current_date() > sprint_h.sprint_start_date
            )
                then 'Open'
            --  opened before sprint start and resolved in the next sprint
            when (
                issues.created_at <= sprint_h.sprint_start_date
                and issues.resolved_at >= sprint_h.sprint_start_date
                and issues.resolved_at >= sprint_h.sprint_complete_date
            )
                then 'Open'
            -- opened in a sprint, but resolved in next sprint
            when (
                issues.created_at between sprint_h.sprint_start_date and sprint_h.sprint_complete_date
                and issues.resolved_at >= sprint_h.sprint_complete_date
            )
                then 'Open'
        end as issue_sprint_status_open,
        case
            when issues.created_at between sprint_h.sprint_start_date and sprint_h.sprint_complete_date
                then 'Created'
        end as issue_sprint_status_created,
        issues.first_sprint_added_time,
        coalesce(
            issues.first_sprint_added_time between
            timeadd(hour, 1, sprint_h.sprint_start_date) and sprint_h.sprint_complete_date, false
        ) as issue_added_during_sprint
    from
        sprint_field_history as sprint_h
        left join {{ ref('int_jira_deel__issues') }} as issues
            on sprint_h.issue_id = issues.issue_id
)

select distinct
    {{ dbt_utils.generate_surrogate_key(['issue_id', 'sprint_name']) }} as sprint_history_pk_id,
    *
from
    issue_last_status_in_sprint
order by issue_id asc, sprint_name desc
