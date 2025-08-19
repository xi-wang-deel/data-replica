-- stg_deel_wallets__accounts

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
        id as wallet_account_id,
        external_id,
        external_id_type,
        external_public_id,

        -- Strings
        kyc_status,
        kyc_level,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_wallets_stream', 'accounts') }}
    where "_meta/op" != 'd'
)

select *
from final
