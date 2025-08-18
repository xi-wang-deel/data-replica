-- stg_deel_verifications__background_check_accounts

{{
  config(
    materialized = 'view',
    schema = 'deel_verifications',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        id as background_check_account_id,
        creator_id,
        organization_id,
        external_id,
        api_key,
        webhook_secret,

        -- Strings
        provider,
        status,

        -- Booleans
        should_store_results,

        -- Timestamps
        created_at::timestamptz as created_at,
        updated_at::timestamptz as updated_at

    from {{ source('deel_verifications_stream', 'background_check_accounts') }}
    where "_meta/op" != 'd'
)

select *
from final
