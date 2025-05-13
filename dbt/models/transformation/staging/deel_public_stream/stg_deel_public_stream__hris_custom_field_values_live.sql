-- stg_deel_public_stream__hris_custom_field_values_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as hris_custom_field_value_id,

        -- IDs
        public_id,
        custom_field_id,
        parent_id,

        -- Strings
        "_meta/op" as meta_op,
        value,

        -- Numerics
        position,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        updated_at,
        flow_published_at,
        created_at

    from {{ source('deel_public_stream', 'hris_custom_field_values_live') }}
    where "_meta/op" != 'd'
)

select *
from final
