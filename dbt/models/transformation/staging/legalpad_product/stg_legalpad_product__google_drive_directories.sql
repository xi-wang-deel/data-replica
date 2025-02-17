--stg_legalpad_product__google_drive_directories.sql

{{
  config(
    materialized = 'view',
    schema = 'product_legalpad',
    tags = ['legalpad_product']
  )
}}

with final as (
    select
        -- ids
        id as directory_id,
        case_id,
        user_id,
        section_id,
        petitioner_id,
        token,
        parent_token,

        -- strings
        name,

        -- booleans

        -- numerics

        -- dates
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced

    from {{ source('app2', 'google_drive_googledrivedirectories') }}
    where deleted_at is null
)

select *
from final
