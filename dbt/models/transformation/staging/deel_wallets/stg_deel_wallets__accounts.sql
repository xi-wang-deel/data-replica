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
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_wallets', 'accounts') }}
    where _fivetran_deleted = false
)

select *
from final
