-- fact_jira_sprint_issue_status_history.sql

{{ config(
    materialized = 'table',
    unique_key = 'jira_sprint_issue_status_history_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
    persist_docs={"relation": true, "columns": true}
) }}

with status_changelogs as (
    select *
    from
        {{ ref('fact_jira_issues_sprint_changelog') }}
    where
        field_name = 'Status'
        and status_update is not null
),

sprints as (
    select distinct
        spr_h.sprint_id,
        spr_h.sprint_start_date,
        spr_h.sprint_end_date,
        spr_h.issue_id,
        issues.first_sprint_added_time,
        changelog.status_update,
        changelog.field_updated_at
    from
        {{ ref('int_jira_deel__sprints_history') }} as spr_h
        left join {{ ref('int_jira_deel__issues') }} as issues
            on spr_h.issue_id = issues.issue_id
        left join status_changelogs as changelog
            on
                spr_h.sprint_id = changelog.sprint_id
                and spr_h.issue_id = changelog.issue_id
    where
        true
        and spr_h.sprint_start_date >= '2022-12-01'
),

date_spine_crossjoin as (
    select distinct
        dates.date,
        sprints.sprint_id,
        sprints.sprint_start_date,
        sprints.sprint_end_date,
        sprints.issue_id
    from
        sprints as sprints
        cross join {{ ref('dim_date') }} as dates
    where
        cast(dates.date as date) >= cast(sprints.first_sprint_added_time as date)
        and cast(dates.date as date) >= cast(sprints.sprint_start_date as date)
        and cast(dates.date as date) <= cast(sprints.sprint_end_date as date)
        and cast(dates.date as date) < current_date()
        and sprints.issue_id is not null
),

issues as (
    select distinct
        date_spine.date,
        date_spine.issue_id,
        date_spine.sprint_id,
        date_spine.sprint_start_date,
        date_spine.sprint_end_date,
        sprints.status_update,
        sprints.field_updated_at
    from
        date_spine_crossjoin as date_spine
        left join sprints as sprints
            on
                date_spine.issue_id = sprints.issue_id
                and date_spine.sprint_id = sprints.sprint_id
                and cast(sprints.field_updated_at as date) = date_spine.date
    qualify row_number() over (
        partition by
            date_spine.sprint_id, date_spine.issue_id,
            date_spine.date
        order by date_spine.date desc, sprints.field_updated_at desc
    ) = 1
),

end_status as (
    select
        date,
        sprint_id,
        issue_id,
        status_update,
        coalesce(status_update, lag(status_update, 1, 'To Do') ignore nulls over (partition by issue_id order by date, sprint_end_date))
            as status_end_day,
        sprint_start_date,
        sprint_end_date
    from
        issues
),

final as (
    select
        {{ dbt_utils.surrogate_key(['date' , 'issue_id', 'sprint_id']) }} as jira_sprint_issue_status_history_id,
        date,
        sprint_id,
        issue_id,
        coalesce(lag(status_end_day, 1) over (partition by issue_id order by date asc), 'To Do') as status_beginning_day,
        status_end_day,
        sprint_start_date,
        sprint_end_date
    from
        end_status
)

select *
from
    final
