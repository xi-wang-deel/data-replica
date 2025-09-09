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
        confirmed_at
        -- Semi-structured data

    from {{ source('deel_payments', 'debit_confirmations') }}
    where
        _fivetran_deleted = false
)

select *
from final
