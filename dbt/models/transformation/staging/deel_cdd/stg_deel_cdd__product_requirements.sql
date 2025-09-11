-- stg_deel_cdd__product_requirements

{{
  config(
    materialized = 'view',
    schema = 'deel_cdd',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as product_requirement_id,

        -- IDs

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,

        -- Semi-structured data
        parse_json(products_config::varchar) as products_config

        -- Other

    from {{ source('deel_cdd_stream', 'product_requirements') }}
    where "_meta/op" != 'd'
)

select *
from final
