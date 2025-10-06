-- stg_deel_plugins_platform__organization_apps

{{
  config(
    materialized = 'view',
    schema = 'deel_plugins_platform',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['id', 'dbt_valid_to']) }} as unique_key,
        id as organization_app_id,
        app_id as organization_app_app_id,
        deel_organization_id as organization_app_deel_organization_id,
        parent_app_id as organization_app_parent_app_id,
        organization_id_old as organization_app_organization_id_old,

        -- Strings
        status as organization_app_status,

        -- Numerics

        -- Booleans
        _fivetran_deleted as organization_app_fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at as organization_app_updated_at,
        last_permission_update_at as organization_app_last_permission_update_at,
        created_at as organization_app_created_at,
        dbt_valid_from,
        dbt_valid_to

        -- Semi-structured data

        -- Other

    from {{ ref('deel_plugins_platform__organization_apps_snapshot') }}
    where _fivetran_deleted = false
)

select *
from final