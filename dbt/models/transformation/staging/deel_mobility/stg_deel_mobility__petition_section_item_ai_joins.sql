-- stg_deel_mobility__petition_section_item_ai_joins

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
        id as petition_section_item_ai_join_id,

        -- IDs
        petition_section_item_ai_id,
        petition_section_ai_id,

        -- Strings

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_mobility_stream', 'petition_section_section_item_ai_joins') }}
    where "_meta/op" != 'd'
)

select *
from final
