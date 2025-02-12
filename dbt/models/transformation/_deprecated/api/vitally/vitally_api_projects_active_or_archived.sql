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
        project_id,
        created_at,
        actual_completion_date,
        traits,
        owned_by_vitally_user,
        archived_at,
        project_status,
        target_start_date,
        organization_id,
        target_completion_date,
        project_category_id,
        account_id,
        duration_in_days,
        actual_start_date,
        project_account,
        project_status_id,
        project_name,
        owned_by_vitally_user_id,
        project_category,
        updated_at,
        dbt_updated_at
    from {{ ref('vitally_api_projects_archived') }}
),

cte_active as (
    select
        a.project_id,
        a.created_at,
        a.actual_completion_date,
        a.traits,
        a.owned_by_vitally_user,
        a.archived_at,
        a.project_status,
        a.target_start_date,
        a.organization_id,
        a.target_completion_date,
        a.project_category_id,
        a.account_id,
        a.duration_in_days,
        a.actual_start_date,
        a.project_account,
        a.project_status_id,
        a.project_name,
        a.owned_by_vitally_user_id,
        a.project_category,
        a.updated_at,
        a.dbt_updated_at
    from {{ ref('vitally_api_projects') }} as a
        left join cte_archived on a.project_id = cte_archived.project_id
    where cte_archived.project_id is null
)

-- noqa: disable=L057
select
    project_id,
    created_at,
    actual_completion_date,
    traits,
    owned_by_vitally_user,
    archived_at,
    project_status,
    target_start_date,
    organization_id,
    target_completion_date,
    project_category_id,
    account_id,
    duration_in_days,
    actual_start_date,
    project_account,
    project_status_id,
    project_name,
    owned_by_vitally_user_id,
    project_category,
    updated_at,
    dbt_updated_at
from cte_active

union all

select
    project_id,
    created_at,
    actual_completion_date,
    traits,
    owned_by_vitally_user,
    archived_at,
    project_status,
    target_start_date,
    organization_id,
    target_completion_date,
    project_category_id,
    account_id,
    duration_in_days,
    actual_start_date,
    project_account,
    project_status_id,
    project_name,
    owned_by_vitally_user_id,
    project_category,
    updated_at,
    dbt_updated_at
from cte_archived
