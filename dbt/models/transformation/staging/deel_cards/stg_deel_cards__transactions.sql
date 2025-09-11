-- stg_deel_cards__transactions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as transaction_id,
        cardid as card_card_id,
        userid as card_user_id,
        merchantid as merchant_id,
        terminalid as terminal_id,
        external_root_tx_id,
        card_issuer_id,
        transaction_group_id,

        -- Strings
        transactioncurrency as transaction_currency,
        merchantname as merchant_name,
        lower(status) as status,
        declinereason as decline_reason,
        lower(type) as type,
        ref,
        accountcurrency as account_currency,
        merchantcity as merchant_city,
        merchantcountry as merchant_country,
        authcode as auth_code,
        originalauthorizationcode as original_authorization_code,
        retrievalreferencenumber as retrieval_reference_number,
        posentrycapabilitycode as pos_entry_capability_code,
        posconditioncode as pos_condition_code,
        acquiringinstitutioncode as acquiring_institution_code,
        acquirercountrycode as acquirer_country_code,
        case
            when posconditioncode = '' then null
            when posconditioncode = '59' then 'digital'
            else 'in_person'
        end as transaction_type,
        mcc,

        -- Numerics
        try_to_number(transactionamount::varchar) as transaction_amount,
        try_to_number(accountamount::varchar) as account_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        timestamp::timestamp_tz as transaction_at,
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,

        -- Semi-structured data
        parse_json(apitransaction::varchar) as api_transaction
    from
        {{ source('deel_cards_stream', 'transactions') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
