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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'document_tags') }}
    where "_meta/op" != 'd'
)

select *
from final
