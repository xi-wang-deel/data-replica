-- stg_deel_public__legal_entity_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'legal_entity_setting_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as legal_entity_setting_id,
        legal_entity_id,
        public_id,

        -- Strings
        key,
        value::boolean as value,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data
    from {{ source('deel_public_stream', 'legal_entity_setting') }}
    where "_meta/op" != 'd'
)

select *
from final
