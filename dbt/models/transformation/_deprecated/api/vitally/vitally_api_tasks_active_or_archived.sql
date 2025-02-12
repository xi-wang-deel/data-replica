{{
  config(
    materialized = 'view',
    schema = 'api_vitally',
    tags = ['vitally_api'],
    enabled = false
  )
}}

with cte_archived as (
    select
        task_id,
        account_id,
        account,
        category_id,
        category,
        assigned_to_detail,
        assigned_to,
        completed_by_detail,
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
        vitally_api_tasks.task_id,
        vitally_api_tasks.account_id,
        vitally_api_tasks.account,
        vitally_api_tasks.category_id,
        vitally_api_tasks.category,
        vitally_api_tasks.assigned_to_detail,
        vitally_api_tasks.assigned_to,
        vitally_api_tasks.completed_by_detail,
        vitally_api_tasks.completed_by,
        vitally_api_tasks.organization_id,
        vitally_api_tasks.external_id,
        vitally_api_tasks.name,
        vitally_api_tasks.due_date,
        vitally_api_tasks.completed_at,
        vitally_api_tasks.description,
        vitally_api_tasks.tags,
        vitally_api_tasks.traits,
        vitally_api_tasks.projects,
        vitally_api_tasks.created_at,
        vitally_api_tasks.updated_at,
        vitally_api_tasks.archived_at,
        vitally_api_tasks.dbt_updated_at
    from {{ ref('vitally_api_tasks') }}
        left join cte_archived on vitally_api_tasks.task_id = cte_archived.task_id
    where cte_archived.task_id is null
)

-- noqa: disable=L057
select
    task_id,
    account_id,
    account,
    category_id,
    category,
    assigned_to_detail,
    assigned_to,
    completed_by_detail,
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
    account,
    category_id,
    category,
    assigned_to_detail,
    assigned_to,
    completed_by_detail,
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
