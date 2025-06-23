-- stg_deel_wallets__transactions

{{
  config(
    materialized = 'view',
    schema = 'deel_wallets',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as transaction_id,
        operation_id,
        wallet_id,
        transaction_group_id,

        -- Strings
        transaction_type,
        operation_key,
        state,
        currency,

        -- Numerics
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at,

        -- Semi-structured data
        metadata

        -- Other

    from {{ source('deel_wallets', 'transactions') }}
    where _fivetran_deleted = false
)

select *
from final
