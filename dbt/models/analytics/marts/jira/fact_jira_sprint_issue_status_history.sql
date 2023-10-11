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
    select c.*
    from
        {{ ref('fact_jira_issues_sprint_changelog') }} as c
    where
        c.field_name = 'Status'
        and c.status_update is not null
),

sprints as (
    select distinct
        sh.sprint_id,
        sh.sprint_start_date,
        sh.sprint_end_date,
        sh.issue_id,
        ji.first_sprint_added_time,
        c.status_update,
        c.field_updated_at
    from
        {{ ref('int_jira_deel__sprints_history') }} as sh
        left join {{ ref('int_jira_deel__issues') }} as ji
            on sh.issue_id = ji.issue_id
        left join status_changelogs as c
           on c.sprint_id = sh.sprint_id
               and c.issue_id = sh.issue_id
    where
        true
        and sh.sprint_start_date >= '2022-12-01'
),

date_spine_crossjoin as (
    select distinct
        d.date,
        s.sprint_id,
        s.sprint_start_date,
        s.sprint_end_date,
        s.issue_id
    from
        sprints as s
        cross join {{ ref('dim_date') }} as d
            where cast(d.date as date) >= cast(s.first_sprint_added_time as date)
                and cast(d.date as date) >= cast(s.sprint_start_date as date)
                    and cast(d.date as date) <= cast(s.sprint_end_date as date)
                        and cast(d.date as date) < current_date()
                            and s.issue_id is not null
),

issues as (
    select distinct
        dsc.date,
        dsc.issue_id,
        dsc.sprint_id,
        dsc.sprint_start_date,
        dsc.sprint_end_date,
        c.status_update,
        c.field_updated_at
    from
        date_spine_crossjoin as dsc
        left join sprints as c
            on c.issue_id = dsc.issue_id
            and dsc.sprint_id = c.sprint_id
            and cast(c.field_updated_at as date) = dsc.date
    qualify row_number() over(partition by dsc.sprint_id, dsc.issue_id, dsc.date order by dsc.date desc, c.field_updated_at desc) = 1
),

end_status as (
    select
        i.date,
        i.sprint_id,
        i.issue_id,
        i.status_update,
        coalesce(status_update, lag(status_update, 1, 'To Do') ignore nulls over (partition by issue_id order by date, sprint_end_date)) as status_end_day,
        i.sprint_start_date,
        i.sprint_end_date
    from
        issues as i
),

final as (
    select
        {{ dbt_utils.surrogate_key(['date' , 'issue_id', 'sprint_id']) }} as jira_sprint_issue_status_history_id,
        date,
        sprint_id,
        issue_id,
        coalesce(lag(status_end_day, 1) over(partition by issue_id order by date asc), 'To Do') as status_beginning_day,
        status_end_day,
        sprint_start_date,
        sprint_end_date
    from
        end_status
)

select *
from
    final
