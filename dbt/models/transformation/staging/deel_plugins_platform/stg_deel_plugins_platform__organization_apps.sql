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
        _fivetran_synced as organization_app_fivetran_synced,
        last_permission_update_at as organization_app_last_permission_update_at,
        created_at as organization_app_created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_plugins_platform', 'organization_apps') }}
    where _fivetran_deleted = false
)

select *
from final
