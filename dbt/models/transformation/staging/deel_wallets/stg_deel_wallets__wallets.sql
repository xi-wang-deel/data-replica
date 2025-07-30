-- stg_deel_wallets__wallets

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
        id as wallet_id,
        account_id,
        provider_account_id,

        -- Strings
        purpose,
        currency,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        _record_merged_at as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_wallets_stream', 'wallets') }}
    where "_meta/op" != 'd'
)

select *
from final
