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
        enabled as app_enabled,

        -- Dates

        -- Timestamps
        requires_update_after::timestamp_tz as app_requires_update_after,
        updated_at::timestamp_tz as app_updated_at,
        _record_merged_at::timestamp_tz as app_fivetran_synced,
        created_at::timestamp_tz as app_created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_plugins_platform_stream', 'apps') }}
    where
        "_meta/op" != 'd'
        and app_created_at is not null
)

select * from final
qualify row_number() over (partition by app_id order by app_created_at desc) = 1
