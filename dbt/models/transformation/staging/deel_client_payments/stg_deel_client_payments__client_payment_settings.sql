-- stg_deel_client_payments__client_payment_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_client_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as client_payment_settings_id,
        public_id as client_payment_settings_uuid,
        organization_public_id as organization_uuid,

        -- Strings

        -- Numerics
        late_payment_fee,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at

        -- Semi-structured data
    from {{ source('deel_client_payments_stream', 'client_payment_settings') }}
    where "_meta/op" != 'd'
)

select *
from final
