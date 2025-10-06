-- wallets

{{
  config(
    materialized = 'table',
    unique_key = 'wallet_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        wallet.wallet_id,
        wallet.profile_id,
        wallet.account_id,
        -- Strings
        wallet.status,
        account.status_reason,
        case
            when wallet.status = 'NEW' then wallet.error_reason
            else account.status_error_description
        end as status_error_description,
        account.status_error_description_details,
        wallet.provider_ref,
        wallet.provider,
        -- Booleans
        wallet.has_accepted_tnc,
        -- Integers
        -- Timestamps
        wallet.created_at::timestamp_tz as created_at,
        wallet.tnc_accepted_at::timestamp_tz as tnc_accepted_at,
        wallet.updated_at::timestamp_tz as updated_at

    from {{ ref('stg_deel_public__wallets') }} as wallet
        left join {{ ref('stg_deel_fin_account_factory__accounts') }} as account
            on wallet.account_id = account.fin_account_id
)

select *
from final
