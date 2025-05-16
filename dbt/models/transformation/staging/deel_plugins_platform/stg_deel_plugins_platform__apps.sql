-- stg_deel_plugins_platform__apps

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
        id as app_id,
        parent_app_id as app_parent_app_id,

        -- Strings
        icon as app_icon,
        description as app_description,
        name as app_name,
        permissions as app_permissions,
        namespace as app_namespace,

        -- Numerics

        -- Booleans
        _fivetran_deleted as app_fivetran_deleted,
        enabled as app_enabled,

        -- Dates

        -- Timestamps
        requires_update_after as app_requires_update_after,
        updated_at as app_updated_at,
        _fivetran_synced as app_fivetran_synced,
        created_at as app_created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_plugins_platform', 'apps') }}
    where _fivetran_deleted = false
)

select *
from final
