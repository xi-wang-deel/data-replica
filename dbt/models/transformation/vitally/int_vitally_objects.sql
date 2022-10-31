{{
  config(
    materialized = 'table',
    schema = 'vitally',
    unique_key = 'vitally_object_id',
    tags = ['hourly']
  )
}}

select
    task_id as vitally_object_id,
    account_id,
    category_id,
    assignee_id,
    'task' as type,
    vitally_link,
    title,
    description,
    due_date,
    completed_at,
    created_at,
    tags,
    projects
from {{ ref('stg_vitally_api__tasks') }}

union all -- union the tasks and notes into a single source

select
    note_id as vitally_object_id,
    account_id,
    category_id,
    assignee_id,
    'note' as type,
    vitally_link,
    title,
    description,
    due_date,
    completed_at,
    created_at,
    tags,
    null as projects
from {{ ref('stg_vitally_api__notes') }}
