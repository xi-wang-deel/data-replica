-- int_deel_card_transactions.sql

{{
  config(
    materialized = 'table',
    unique_key = 'card_transaction_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with card_transactions as (
    select
        ct.*,
        ci.issuer as card_issuer
    from {{ ref('stg_deel_cards__transactions') }} as ct
        left join {{ ref('stg_deel_cards__card_issuers') }} as ci
            on ct.card_issuer_id = ci.card_issuer_id
),

awx as (
    select
        * exclude (transaction_amount, account_amount, transaction_id),
        first_value(transaction_id) over (partition by external_root_tx_id, status order by transaction_at) as transaction_id,
        sum(transaction_amount) over (partition by external_root_tx_id, status) as transaction_amount,
        sum(account_amount) over (partition by external_root_tx_id, status) as account_amount
    from card_transactions
    where
        card_issuer = 'AWX'
        and external_root_tx_id is not null
    qualify row_number() over (partition by external_root_tx_id order by transaction_at desc) = 1
    -- qualify required as there are many transaction_ids per external_root_tx_id. Here we take the latest record which remove duplicates in approved or pending statuses

    union all

    select
        * exclude (transaction_amount, account_amount, transaction_id),
        transaction_id,
        transaction_amount,
        account_amount
    from card_transactions
    where
        card_issuer = 'AWX'
        and external_root_tx_id is null

),

nium as (
    select
        * exclude (transaction_amount, account_amount, transaction_id),
        transaction_id,
        transaction_amount,
        account_amount
    from card_transactions
    where card_issuer = 'NIUM'
),

-- the reasoning for seperating the two providers is to standardise the way we see their transactional
-- data in the final CTE. AWX sends pending + approved (where approved can be split into many records) with no reasoning. This means it throws out our metrics when compared to NIUM)
unioned as (
    select *
    from awx

    union all

    select *
    from nium
),

final as (
    select
        -- IDs
        ct.transaction_id as card_transaction_id,
        ct.card_card_id as card_id,
        coalesce(ct.card_user_id, cc.card_user_id) as card_user_id,
        cu.contractor_id,
        ct.merchant_id,
        ct.terminal_id,
        ct.card_issuer_id,
        ct.transaction_group_id,
        ct.external_root_tx_id,
        -- Strings
        ct.transaction_currency,
        ct.merchant_name,
        ct.status,
        ct.decline_reason,
        ct.type,
        ct.ref,
        ct.account_currency,
        ct.merchant_city,
        ct.merchant_country,
        ct.auth_code,
        ct.original_authorization_code,
        ct.retrieval_reference_number,
        ct.pos_entry_capability_code,
        ct.pos_condition_code,
        ct.acquiring_institution_code,
        ct.acquirer_country_code,
        ct.transaction_type,
        cmc.combined_description,
        cmc.irs_description,
        ct.card_issuer,

        -- Numerics
        abs(ct.transaction_amount) as transaction_amount,
        abs(ct.account_amount) as account_amount,
        nullif(ct.mcc, '')::int as mcc,

        -- Booleans
        iff(cmc.irs_reportable = 'Yes', true, false) as is_irs_reportable,

        -- Dates

        -- Timestamps
        ct.transaction_at,
        ct.created_at,
        ct.updated_at,
        ct.deleted_at

        -- Semi-structured data
    from unioned as ct
        left join {{ ref('int_deel_card_cards') }} as cc
            on ct.card_card_id = cc.card_id
        inner join {{ ref('stg_deel_cards__users') }} as cu
            on cu.card_user_id = coalesce(ct.card_user_id, cc.card_user_id)
        left join {{ ref('card_mcc_codes') }} as cmc
            on cmc.mcc = nullif(ct.mcc, '')::int
)

select *
from final
