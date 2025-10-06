-- stg_deel_payments__provider_settings

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as provider_settings_id,
        public_id as provider_settings_uuid,

        -- Strings
        country,
        currency,
        provider,
        type,
        value,
        label,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data
    from {{ source('deel_payments_stream', 'provider_settings') }}
    where "_meta/op" != 'd'
)

select *
from final
