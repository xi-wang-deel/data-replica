-- stg_deel_public__custom_widgets

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as custom_widget_id,
        -- IDs
        organization_id,

        -- Strings
        updated_by,
        deleted_by,
        created_by,
        title,
        description,

        -- Numerics

        -- Booleans
        is_global,
        workers_only,
        is_enabled,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        deleted_at::timestamp_tz as deleted_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'custom_widgets') }}
    where "_meta/op" != 'd'
)

select *
from final
