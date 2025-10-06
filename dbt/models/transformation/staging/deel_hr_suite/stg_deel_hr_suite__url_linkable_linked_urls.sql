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
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'url_linkable_linked_urls') }}
    where "_meta/op" != 'd'
)

select *
from final
