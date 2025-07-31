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
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        updated_at,
        created_at,

        -- Semi-structured data
        details

        -- Other

    from {{ source('deel_mobility', 'petition_section_item_ai_groups') }}
    where _fivetran_deleted = false
)

select *
from final
