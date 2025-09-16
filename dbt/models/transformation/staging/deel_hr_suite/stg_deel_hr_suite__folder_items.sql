-- stg_deel_hr_suite__folder_items

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as folder_item_id,
        -- IDs
        created_by_hris_organization_user_id,
        folder_id,
        item_id,

        -- Strings
        type_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        created_at,
        updated_at
    from {{ source('deel_hr_suite_stream', 'folder_items') }}
    where "_meta/op" != 'd'
)

select *
from final
