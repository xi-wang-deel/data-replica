-- stg_deel_hr_suite__linked_urls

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
        id as linked_url_id,

        -- IDs

        -- Strings
        name,
        url,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'linked_urls') }}
    where _fivetran_deleted = false
)

select *
from final
