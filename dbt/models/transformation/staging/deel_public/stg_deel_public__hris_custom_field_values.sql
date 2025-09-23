-- stg_deel_public__hris_custom_field_values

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
        id as hris_custom_field_value_id,

        -- IDs
        custom_field_id,
        parent_id,
        public_id,

        -- Strings
        value,

        -- Numerics
        position,

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'hris_custom_field_values') }}
    where "_meta/op" != 'd'
)

select *
from final
