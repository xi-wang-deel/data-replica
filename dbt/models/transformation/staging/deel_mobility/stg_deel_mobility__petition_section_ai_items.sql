-- stg_deel_mobility__petition_section_ai_items

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as petition_section_ai_item_id,

        -- IDs
        group_id,
        document_id,

        -- Strings
        link,
        title,
        strength,
        status,
        document_name,
        summary,

        -- Numerics
        ranking,

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,

        -- Semi-structured data
        parse_json(details) as details

        -- Other

    from {{ source('deel_mobility_stream', 'petition_section_ai_items') }}
    where "_meta/op" != 'd'
)

select *
from final
