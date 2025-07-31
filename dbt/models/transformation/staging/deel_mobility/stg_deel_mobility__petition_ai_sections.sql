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
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at,

        -- Semi-structured data
        suggested_docs

        -- Other

    from {{ source('deel_mobility', 'petition_ai_sections') }}
    where _fivetran_deleted = false
)

select *
from final
