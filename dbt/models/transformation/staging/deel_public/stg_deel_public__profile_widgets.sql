-- stg_deel_public__profile_widgets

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
        id as profile_widget_id,
        -- IDs
        custom_widget_id,
        profile_id,
        widget_id,

        -- Strings
        position,

        -- Numerics
        "ORDER" as widget_order,
        mobile_order,

        -- Booleans
        is_installed,

        -- Dates

        -- Timestamps
        deleted_at,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'profile_widgets') }}
    where _fivetran_deleted = false
)

select *
from final
