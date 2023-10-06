-- rpt_vitally_task_activity_rolling_30days.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with dates as (
    select *
    from {{ ref('dim_date') }}
    where
        date >= current_date - interval '30 days'
        and date < current_date
),

tasks as (
    select
        task_id,
        organization_id,
        task_vitally_link,
        task_category_id,
        task_category_name,
        task_assignee_email,
        task_created_at::date as task_created_date,
        task_due_date,
        task_completed_date,
        coalesce(task_completed_date, current_date) as end_date, -- required for tasks with no completion date
        least(task_created_date, coalesce(task_due_date, current_date)) as start_date -- if a task if created 90 days ago but due 30 days ago, we should include
    from {{ ref('vitally_tasks_api') }}
),

final as (
    select
        {{ dbt_utils.surrogate_key(['d.date', 't.task_id']) }} as unique_key,
        d.date,
        t.task_id,
        t.organization_id,
        t.task_category_id,
        t.task_category_name,
        t.task_vitally_link,
        t.task_assignee_email,
        t.task_completed_date = d.date as was_task_complete,
        (t.task_completed_date > t.task_due_date or t.task_completed_date is null) and t.task_due_date < d.date as was_task_overdue,
        (was_task_complete = false or t.task_completed_date is null) and (was_task_overdue = false) as was_task_open,
        t.task_due_date is null as was_task_missing_due_date,

        -- ignore column order as status field dependent on booleans
        case
            when was_task_complete = true then 'complete'
            when was_task_overdue = true then 'overdue'
            when was_task_open = true then 'open'
            when was_task_missing_due_date = true then 'no due date set'
            else 'N/A'
        end as backlog_status,

        t.task_created_date,
        t.task_due_date,
        t.task_completed_date
    from
        dates as d
        inner join tasks as t
            on d.date >= t.start_date and d.date <= t.end_date
)

select *
from final
