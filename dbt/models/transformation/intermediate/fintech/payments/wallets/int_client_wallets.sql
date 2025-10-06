-- int_client_wallets

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with client_wallet_accounts as (
    select
        provider_wallet_id,
        legal_entity_id::varchar as legal_entity_id,
        provider,
        status,
        status_reason,
        status_error_description,
        status_error_description_details,
        currency,
        created_at,
        account_type
    from {{ ref('stg_deel_fin_account_factory__accounts') }}
    where account_type in ('BUSINESS_CONTRACTOR', 'BUSINESS')
),

client_tnc_tasks as (
    select distinct legal_entity_id
    from {{ ref('stg_deel_public__profile_tasks') }}
    where
        type = 'ALVIERE_TERMS_AND_CONDITIONS'
        and legal_entity_id is not null
),

client_wallets_join as (
    /*
    We need this join as there are two ways to create a client wallet account.
    1. After the clients signs the T&Cs
    2. Manually through the fin account factory cron job
    There might be clients eligible for wallet (have received T&Cs) but have not yet accepted T&Cs
    and there might be clients for whom we created the wallet but have not yet received T&Cs
    */
    select
        client_wallet_accounts.provider_wallet_id,
        coalesce(client_wallet_accounts.legal_entity_id, client_tnc_tasks.legal_entity_id) as legal_entity_id,
        client_wallet_accounts.provider,
        client_wallet_accounts.currency,
        client_wallet_accounts.status,
        client_wallet_accounts.status_reason,
        client_wallet_accounts.status_error_description,
        client_wallet_accounts.status_error_description_details,
        client_wallet_accounts.created_at,
        client_wallet_accounts.account_type
    from client_wallet_accounts
        full outer join client_tnc_tasks
            on client_wallet_accounts.legal_entity_id = client_tnc_tasks.legal_entity_id
),

client_wallet_enablement as (
    select
        org_settings.organization_id,
        legal_entities.legal_entity_id,
        org_settings.value::boolean as is_wallet_enabled
    from {{ ref('stg_deel_public__organization_settings') }} as org_settings
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_entities
            on org_settings.organization_id = legal_entities.organization_id
    where org_settings.key = 'deel-payments-usc-alviere'
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['client_wallets_join.legal_entity_id' , 'client_wallets_join.account_type', 'client_wallets_join.status']) }}
            as unique_key,
        client_wallets_join.provider_wallet_id,
        client_wallets_join.legal_entity_id,
        -- Strings
        client_wallets_join.account_type,
        client_wallets_join.provider,
        client_wallets_join.currency,
        client_wallets_join.status,
        client_wallets_join.status_reason,
        client_wallets_join.status_error_description,
        client_wallets_join.status_error_description_details,
        -- Booleans
        cwtnc.terms_and_condition_accepted_at is not null as has_accepted_tnc,
        coalesce(client_wallet_enablement.is_wallet_enabled, false) as is_wallet_enabled,
        -- Integers
        -- Timestamps
        client_wallets_join.created_at,
        cwtnc.terms_and_condition_accepted_at as tnc_accepted_at
    from client_wallets_join
        left join {{ ref('stg_deel_client_payments__client_wallet_terms_and_conditions') }} as cwtnc
            on client_wallets_join.legal_entity_id = cwtnc.legal_entity_id
        left join client_wallet_enablement
            on client_wallets_join.legal_entity_id = client_wallet_enablement.legal_entity_id
)

select *
from final
