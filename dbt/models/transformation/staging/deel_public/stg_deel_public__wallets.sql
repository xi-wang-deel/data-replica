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
        status_reason['error']::string as error_reason,
        provider_ref,
        provider,
        -- Booleans
        tnc_accepted_at is not null as has_accepted_tnc,
        -- Integers
        -- Timestamps
        created_at,
        tnc_accepted_at,
        updated_at

    from {{ source('deel_public', 'wallets') }}
    where _fivetran_deleted = false
)

select *
from final
