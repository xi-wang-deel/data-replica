-- stg_deel_public__hris_profiles_custom_fields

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
        id as hris_profiles_custom_field_id,

        -- IDs
        hris_custom_field_value_id,
        hris_profile_id,
        custom_field_id,
        public_id,

        -- Strings
        value,
        raw_value,

        -- Numerics
        numeric_value,

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'hris_profiles_custom_fields') }}
    where "_meta/op" != 'd'
)

select *
from final
