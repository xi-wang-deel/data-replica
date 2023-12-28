-- stg_deel_payments__transaction.sql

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
        account,
        currency,
        description,

        -- Numerics
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,

        -- Semi-structured data
        data

    from
        {{ source('deel_payments', 'transaction') }}
    where
        _fivetran_deleted = false
)

select *
from final
