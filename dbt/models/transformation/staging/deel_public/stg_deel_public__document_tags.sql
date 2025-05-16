-- stg_deel_public__document_tags

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as document_tag_id,

        -- IDs
        creator_id,
        organization_id,

        -- Strings
        name,
        description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'document_tags') }}
    where _fivetran_deleted = false
)

select *
from final
