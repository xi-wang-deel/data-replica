{{
  config(
    materialized = 'view',
    schema = 'vitally',
    tags = ['vitally', 'vitally_api'],
  )
}}

select
    -- IDs
    task_id,
    account_id,
    category_id,
    assigned_to as assignee_id,
    completed_by as completed_by_id,
    organization_id,
    external_id,
    'https://deel.vitally.io/work/team/tasks/' || task_id as vitally_link,

    -- Strings
    name as title,
    description,

    -- Numerics

    -- Booleans

    -- Dates
    due_date,

    -- Timestamps
    completed_at,
    created_at,
    updated_at,
    dbt_updated_at,

    -- JSON
    trim(regexp_replace(tags, '[^[:ascii:]]')) as tags,
    traits,
    projects
from {{ ref('vitally_api_tasks') }}
