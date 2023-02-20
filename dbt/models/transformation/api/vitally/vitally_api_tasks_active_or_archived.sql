{{
  config(
    materialized = 'view',
    schema = 'api_vitally',
    tags = ['vitally_api'],
  )
}}

with cte_archived as (
  select 
    task_id,
    account_id,
    category_id,
    assigned_to,
    completed_by,
    organization_id,
    external_id,
    name,
    due_date,
    completed_at,
    description,
    tags,
    traits,
    projects,
    created_at,
    updated_at,
    archived_at,
    dbt_updated_at
   from {{ ref('vitally_api_tasks_archived') }}
),

cte_active as (
  select 
    a.task_id,
    a.account_id,
    a.category_id,
    a.assigned_to,
    a.completed_by,
    a.organization_id,
    a.external_id,
    a.name,
    a.due_date,
    a.completed_at,
    a.description,
    a.tags,
    a.traits,
    a.projects,
    a.created_at,
    a.updated_at,
    a.archived_at,
    a.dbt_updated_at
   from {{ ref('vitally_api_tasks') }} a
   left join cte_archived b on a.task_id = b.task_id
   where b.task_id is null
)

-- noqa: disable=L057
select 
    task_id,
    account_id,
    category_id,
    assigned_to,
    completed_by,
    organization_id,
    external_id,
    name,
    due_date,
    completed_at,
    description,
    tags,
    traits,
    projects,
    created_at,
    updated_at,
    archived_at,
    dbt_updated_at
from cte_active

union all 

select 
    task_id,
    account_id,
    category_id,
    assigned_to,
    completed_by,
    organization_id,
    external_id,
    name,
    due_date,
    completed_at,
    description,
    tags,
    traits,
    projects,
    created_at,
    updated_at,
    archived_at,
    dbt_updated_at
from cte_archived