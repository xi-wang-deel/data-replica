-- fact_jira_sprints_history.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
) }}

with sprint_beg_end_status as (
    select
        sprint_id,
        issue_id,
        max(case when date = sprint_start_date::date then status_beginning_day end) as status_beginning_sprint,
        max(case when date = sprint_end_date::date then status_end_day end) as status_end_sprint
    from
        {{ ref('fact_jira_sprint_issue_status_history') }}
    group by
        1, 2
),

final as (
    select distinct
        spr_h.sprint_history_pk_id,
        spr_h.issue_id,
        spr_h.sprint_id,
        spr_h.sprint_start_date,
        spr_h.sprint_end_date,
        spr_h.sprint_name,
        spr_h.sprint_name_or_current,
        spr_h.sprint_goal,
        spr_h.is_last_sprint,
        spr_h.issue_sprint_status_closed,
        spr_h.issue_sprint_status_open,
        spr_h.issue_sprint_status_created,
        spr_h.diff_to_newest_sprint,
        spr_h.issue_added_during_sprint,
        sprint_beg_end_status.status_beginning_sprint,
        sprint_beg_end_status.status_end_sprint
    from
        {{ ref('int_jira_deel__sprints_history') }} as spr_h
        left join sprint_beg_end_status
            on
                spr_h.issue_id = sprint_beg_end_status.issue_id
                and spr_h.sprint_id = sprint_beg_end_status.sprint_id
)

select *
from final
