-- stg_vitally_deel__tasks

{{
  config(
    materialized = 'view',
    schema = 'vitally_deel',
    tags = ['hourly'],
  )
}}

with final as (
    select
        -- IDs
        task_id,
        trim(replace(get_path(projects, '[0]:id'), '"')) as project_id, -- pull out project name from variant - projects
        account_id,
        category_id as task_category_id,
        assigned_to as task_assignee_id,
        completed_by as task_completed_by_id,
        'https://deel.vitally.io/work/team/tasks/' || task_id as task_vitally_link,

        -- Strings
        trim(regexp_replace(name, '[^[:ascii:]]')) as task_name, -- remove emojis
        description as task_description,
        trim(replace(get_path(projects, '[0]:name'), '"')) as project_name, -- pull out project name from variant - projects

        -- Numerics

        -- Booleans
        dayofweek(current_date()) not in (0,7) as is_current_date_weekday,
        completed_at is not null as is_task_completed,
        (is_task_completed = false and due_date < current_date()) or (due_date < completed_at::date and is_task_completed = true) as is_task_late,
        due_date < current_date() and is_task_completed = false as is_task_overdue,
        due_date is null as is_task_missing_due_date,
        (is_task_completed = false or completed_at::date is null) and (is_task_overdue = false) as is_task_open,

        -- Dates
        due_date as task_due_date,
        completed_at::date as task_completed_date,

        -- Timestamps
        completed_at as task_completed_at,
        created_at as task_created_at,
        updated_at as task_updated_at,
        archived_at as task_archived_at,
        dbt_updated_at,

        -- JSON
        trim(trim(replace(trim(regexp_replace(tags, '[^[:ascii:]]')), '","', ', '), '"[]')) as task_tags, -- remove emojis and quotations to create a list of strings by comma
        traits,
        projects
    from {{ ref('vitally_api_tasks_active_or_archived') }}
    where task_archived_at is null
)

select *
from final
