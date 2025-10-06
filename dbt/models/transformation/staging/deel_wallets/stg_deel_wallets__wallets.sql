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
        provider_account_id_old,

        -- Strings
        purpose,
        currency,
        issuer_entity,

        -- Numerics
        total_balance::number as total_balance,
        available_balance::number as available_balance,

        -- Booleans
        balance_enabled,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_wallets_stream', 'wallets') }}
    where "_meta/op" != 'd'
)

select *
from final
