-- int_jira_deel__sprints_history.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

with sprint_field_history as (
    select
        ji.issue_id as issue_id,
        spr.sprint_id as sprint_id,
        spr.start_date as sprint_start_date,
        spr.end_date as sprint_end_date,
        coalesce(try_to_number(split_part(replace(spr.name, 'Sprint '), ' ', 1)),
           try_to_number(split_part(replace(spr.name, 'Sprint '), ' ', 2)),
           try_to_number(split_part(replace(spr.name, 'CON'), ' ', 1)),
           try_to_number(split_part(replace(spr.name, 'CON '), ' ', 1)),
           try_to_number(split_part(replace(spr.name, '[Pay Outs] Sprint '), ' ', 1))) as sprint_name,
        spr.goal as sprint_goal,
        max(case when spr.start_date is not null and spr.start_date < current_date then sprint_name end) over() as max_sprint,
        iff(sprint_name = max_sprint, true, false) as is_last_sprint,
        max_sprint - sprint_name as diff_to_newest_sprint
    from
        {{ ref('stg_jira_deel__issue') }} as ji -- noqa: PRS
        join {{ ref('stg_jira_deel__issue_multiselect_history') }} as imh
            on imh.issue_id = ji.issue_id
        join {{ ref('stg_jira_deel__sprint') }} as spr
            on spr.sprint_id = try_to_number(imh.value)
    where ji._fivetran_deleted = false
        and lower(imh.field_id) in ('customfield_10020')  -- represents the Sprint field in jira
        and imh.is_active = true -- has to be still present when jira task opened
        and spr.start_date is not null
),

issue_last_status_in_sprint as (
    select
        ls.issue_id,
        ls.sprint_id,
        ls.sprint_start_date,
        ls.sprint_end_date,
        ls.sprint_name,
        iff(current_date() between ls.sprint_start_date and ls.sprint_end_date, 'Current sprint', ls.sprint_name::text) as sprint_name_or_current,
        ls.sprint_goal,
        ls.max_sprint,
        ls.is_last_sprint,
        ls.diff_to_newest_sprint,
        ji.created_at,
        ji.resolved_at,
        ji.issue_type,
        ji.priority,
        ji.project_name,
        ji.issue_key,
        case
            when ji.resolved_at between ls.sprint_start_date and ls.sprint_end_date
            then 'Closed'
        end as issue_sprint_status_closed,
        case
            -- opened before sprint start and still open
            when (ji.created_at <= ls.sprint_start_date
                and ji.resolved_at is null
                and current_date() > ls.sprint_start_date)
                then 'Open'
            --  opened before sprint start and resolved in the next sprint
            when (ji.created_at <= ls.sprint_start_date
                and ji.resolved_at >= ls.sprint_start_date
                and ji.resolved_at >= ls.sprint_end_date)
                then 'Open'
            -- opened in a sprint, but resolved in next sprint
            when (ji.created_at between ls.sprint_start_date and ls.sprint_end_date
                and ji.resolved_at >= ls.sprint_end_date)
                then 'Open'
        end as issue_sprint_status_open,
        case
            when ji.created_at between ls.sprint_start_date and ls.sprint_end_date
                then 'Created'
        end as issue_sprint_status_created,
        ji.first_sprint_added_time,
        coalesce(ji.first_sprint_added_time between timeadd(hour, 1, ls.sprint_start_date) and ls.sprint_end_date, false) as issue_added_during_sprint
    from
        sprint_field_history as ls
        left join {{ ref('int_jira_deel__issues') }} as ji
            on ji.issue_id = ls.issue_id
)

select
    {{ dbt_utils.surrogate_key(['c.issue_id', 'c.sprint_name']) }} as sprint_history_pk_id,
    c.*
from
    issue_last_status_in_sprint c
order by issue_id asc, sprint_name desc
