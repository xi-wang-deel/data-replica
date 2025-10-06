-- stg_deel_public__custom_widget_links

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
        id as custom_widget_link_id,
        -- IDs
        custom_widget_id,

        -- Strings
        deleted_by,
        image_key,
        title,
        description,
        created_by,
        url,
        updated_by,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        deleted_at::timestamp_tz as deleted_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'custom_widget_links') }}
    where "_meta/op" != 'd'
)

select *
from final
