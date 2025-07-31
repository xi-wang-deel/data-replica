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
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at,

        -- Semi-structured data
        details

        -- Other

    from {{ source('deel_mobility', 'petition_section_ai_items') }}
    where _fivetran_deleted = false
)

select *
from final
