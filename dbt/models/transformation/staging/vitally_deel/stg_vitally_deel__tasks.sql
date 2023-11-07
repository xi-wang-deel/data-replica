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
        dayofweek(current_date()) not in (0, 7) as is_current_date_weekday,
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
    where
        task_archived_at is null
        and account_id not in ( -- removing ignored/deleted accounts
            '56b7fdbe-01d3-4edd-a939-d44ccb2938f2', -- org: 84539
            'bcaab801-b2cb-4405-8eb5-27d29ad2ebcf', -- org: 82065
            '6939e277-dae8-4eae-8146-13e47e6da103', -- org: 81855
            '89678564-c719-4834-b204-49e0e665765e', -- org: 74935
            '01e28171-58b9-45f6-80c2-0bd866d19f15', -- org: 57214
            '10bcf189-fc6a-4cad-8508-3dbc8bf19c5c', -- org: 35425
            '0d4c9ce5-ba48-455c-bb9f-9e85cf0fa040', -- org: 32655
            'a9fc6514-2f8c-4a5e-85b1-61254e0bef81', -- org: 8403
            '5536b00b-ed67-4af7-b1bb-6c70254c64ab', -- org: 5489
            '5586c1a1-bd78-427f-8314-fbdc5a5922eb', -- org: 5489
            '20706f29-9893-487d-825f-f9a58d94ef6d' -- org: 23993
        )
)

select *
from final
