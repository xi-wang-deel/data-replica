-- stg_deel_mobility__petition_section_item_ai_groups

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
        id as petition_section_item_ai_group_id,

        -- IDs

        -- Strings
        summary,
        strength,
        title,
        status,

        -- Numerics
        ranking,

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,

        -- Semi-structured data
        parse_json(details) as details

        -- Other

    from {{ source('deel_mobility_stream', 'petition_section_item_ai_groups') }}
    where "_meta/op" != 'd'
)

select *
from final
