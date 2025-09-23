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
        parse_json(provider_beneficiary::varchar) as provider_beneficiary,
        wallet_id,


        -- Strings
        currency,
        status,
        storage_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_wallets_stream', 'provider_accounts') }}
    where "_meta/op" != 'd'
)

select *
from final
