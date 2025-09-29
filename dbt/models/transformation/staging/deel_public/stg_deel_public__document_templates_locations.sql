-- stg_deel_public__document_templates_locations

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
        id as document_template_location_id,

        -- IDs
        document_template_id,

        -- Strings
        country,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        flow_published_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(provinces) as provinces

        -- Other

    from {{ source('deel_public_stream', 'document_templates_locations') }}
    where "_meta/op" != 'd'
)

select *
from final
