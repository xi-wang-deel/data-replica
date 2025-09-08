-- stg_deel_payments__debit_confirmations.sql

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
        payment_id,
        treasury_transaction_id,
        -- Strings
        -- Numerics

        -- Booleans
        -- Dates
        -- Timestamps
        confirmed_at::timestamp_tz as confirmed_at,
        -- Semi-structured data

    from {{ source('deel_payments_stream', 'debit_confirmations') }}
    where
        "_meta/op" != 'd'
)

select *
from final
