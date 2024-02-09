-- stg_deel_payments__provider_settings.sql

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
        created_at,
        updated_at

        -- Semi-structured data
    from {{ source('deel_payments', 'provider_settings') }}
    where _fivetran_deleted = false
)

select *
from final
