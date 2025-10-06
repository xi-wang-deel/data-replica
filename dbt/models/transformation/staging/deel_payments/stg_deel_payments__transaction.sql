-- stg_deel_payments__transaction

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
        id as payment_transaction_id,

        -- Strings
        provider,
        provider_ref,
        type,
        NULL as account,
        currency,
        description,

        -- Numerics
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,

        -- Semi-structured data
        parse_json(data) as data

    from
        {{ source('deel_payments_stream', 'transaction') }}
    where
        "_meta/op" != 'd'
)

select *
from final
