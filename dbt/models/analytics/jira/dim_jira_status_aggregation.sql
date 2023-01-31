{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
) }}


with base as (
    select
        cl.issue_id,
        cl.created_at,
        cl.field_name,
        cl.status_update,
        cl.field_updated_at,
        cl.update_is_active,
        ji.legal_request_type
    from {{ ref('int_jira_changelogs') }} as cl
        left join {{ ref('jira_issues') }} as ji
            on ji.issue_id = cl.issue_id
    where cl.field_name = 'Status'
    and cl.status_update not in ('Cancelled', 'Resolved', 'Closed')
    and ji.legal_request_type is not null
    order by cl.issue_id desc, cl.field_updated_at asc
),

day_diff_calculation as (
    select
        issue_id,
        created_at,
        field_name,
        status_update,
        field_updated_at,
        update_is_active,
        lag(field_updated_at) over (partition by issue_id order by issue_id) as diff_day
    from base
    order by issue_id desc, field_updated_at asc
),

add_status_from as (
    select
        issue_id,
        created_at,
        field_name,
        status_update,
        field_updated_at,
        update_is_active,
        diff_day,
        lag(status_update) over (partition by issue_id order by field_updated_at) as status_update_from
    from day_diff_calculation

    where diff_day is not null
),

estimation as (
    select
        issue_id,
        created_at,
        field_name,
        status_update,
        field_updated_at,
        update_is_active,
        diff_day,
        status_update_from,
        case
            when status_update_from = 'Backlog'
                    then timestampdiff(hour,created_at,field_updated_at)
        end as days_as_backlog,
        case
            when status_update_from = 'In Progress' and status_update = 'Pending'
                    then timestampdiff(hour,diff_day,field_updated_at)
        end as days_in_progress,
        case
            when status_update_from = 'Pending' and status_update = 'In Progress'
                    then timestampdiff(hour,diff_day,field_updated_at)
        end as days_pending
    from add_status_from
    where status_update_from is not null
        --and status_update_from <> status_update
),

consolidation as (
    select distinct
        e1.issue_id,
        sum(e1.days_as_backlog) as total_days_in_backlog,
        sum(e1.days_pending) as total_days_in_pending,
        sum(e1.days_in_progress) as total_days_in_progress
    from estimation e1
    group by 1
    order by 1
),

final_overall_count as (
    select
        issue_id,
        coalesce(total_days_in_backlog,0) as total_days_in_backlog,
        coalesce(total_days_in_pending,0) as total_days_in_pending,
        coalesce(total_days_in_progress,0) as total_days_in_progress,
        (coalesce(total_days_in_backlog,0) + coalesce(total_days_in_pending,0) + coalesce(total_days_in_progress,0)) as overall_duration
    from
    consolidation
)

select
    issue_id,
    (total_days_in_backlog / 24) as total_days_in_backlog,
    (total_days_in_pending / 24) as total_days_in_pending,
    (total_days_in_progress / 24) as total_days_in_progress,
    (overall_duration / 24) as overall_duration
from final_overall_count
order by 5 desc
