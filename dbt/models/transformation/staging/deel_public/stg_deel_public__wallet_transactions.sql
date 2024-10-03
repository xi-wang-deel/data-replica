-- stg_deel_public__wallet_transactions

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'wallet_transaction_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as wallet_transaction_id,
        wallet_id,
        transaction_id,
        -- Strings
        provider_ref,
        status,
        transaction_type,
        -- Booleans
        -- Integers
        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'wallet_transactions') }}
    where _fivetran_deleted = false
)

select *
from final
