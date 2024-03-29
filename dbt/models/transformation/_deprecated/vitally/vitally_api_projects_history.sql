{{ config(
    materialized = 'incremental',
    schema = 'vitally',
    tags = ['daily'],
    full_refresh = false,
    enabled = false
) }}

with final as (
    select
        current_date as partition_date,
        {{ dbt_utils.generate_surrogate_key(['project_id', 'partition_date']) }} as unique_key,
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
    from {{ ref('vitally_api_projects_active_or_archived') }}
)

select *
from final
