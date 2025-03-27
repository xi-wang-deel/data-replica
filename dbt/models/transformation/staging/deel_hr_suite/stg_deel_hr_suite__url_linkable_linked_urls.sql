-- stg_deel_hr_suite__url_linkable_linked_urls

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
        id as url_linkable_linked_url_id,

        -- IDs
        linked_url_id,
        url_linkable_id,

        -- Strings
        url_linkable_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'url_linkable_linked_urls') }}
    where _fivetran_deleted = false
)

select *
from final
