-- stg_deel_public__wallets

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'wallet_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as wallet_id,
        profile_id,
        account_id,
        -- Strings
        status,
        provider_ref,
        provider,
        -- Booleans
        -- Integers
        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'wallets') }}
    where _fivetran_deleted = false
)

select *
from final
