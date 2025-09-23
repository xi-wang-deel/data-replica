-- stg_deel_public__hris_profile_custom_fields.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as hris_profile_custom_field_id,
        custom_field_id,
        hris_profile_id,

        -- Strings
        value,
        raw_value,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    from {{ source('deel_public_stream', 'hris_profiles_custom_fields') }}
    where "_meta/op" != 'd'
)

select *
from final
