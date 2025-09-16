-- stg_deel_hr_suite__folders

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
        id as folder_id,
        -- IDs
        marked_as_deleted_by_hris_organization_user_id,
        created_by_hris_organization_user_id,
        updated_by_hris_organization_user_id,
        organization_id,

        -- Strings
        description,
        title,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        updated_at,
        created_at,
        marked_as_deleted_at

    from {{ source('deel_hr_suite_stream', 'folders') }}
    where "_meta/op" != 'd'
)

select *
from final
