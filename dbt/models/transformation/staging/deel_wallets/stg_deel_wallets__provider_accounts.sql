-- stg_deel_wallets__provider_accounts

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
        id as wallet_provider_account_id,
        provider,
        provider_reference,
        provider_beneficiary,


        -- Strings
        currency,
        status,
        storage_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_wallets', 'provider_accounts') }}
    where _fivetran_deleted = false
)

select *
from final
