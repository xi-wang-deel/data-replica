-- stg_deel_public_stream__hris_profiles_custom_fields_live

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
        id as hris_profile_custom_field_id,

        -- IDs
        public_id,
        custom_field_id,
        hris_custom_field_value_id,
        hris_profile_id,

        -- Strings
        raw_value,
        "_meta/op" as meta_op,
        value,

        -- Numerics
        numeric_value,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        flow_published_at,
        updated_at,
        created_at

    from {{ source('deel_public_stream', 'hris_profiles_custom_fields_live') }}
    where "_meta/op" != 'd'
)

select *
from final
