-- stg_deel_mobility__petition_ai_sections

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
        id as petition_ai_section_id,

        -- IDs
        petition_id,

        -- Strings
        section_summary,
        type,
        strength,
        section_name,

        -- Numerics
        ranking,

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(suggested_docs) as suggested_docs

        -- Other

    from {{ source('deel_mobility_stream', 'petition_ai_sections') }}
    where "_meta/op" != 'd'
)

select *
from final
