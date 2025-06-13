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

awx_transactions as (
    select
        *,
        count(case when status = 'approved' then 1 end)
            over (partition by external_root_tx_id) as approved_count,
        rank() over (
            partition by external_root_tx_id
            order by
                case
                    when status = 'approved' then 1
                    when status = 'declined' then 2
                    when status = 'pending' then 3
                end
        ) as rank
    from card_transactions
    where card_issuer = 'AWX'
),

awx as (
    select * exclude (approved_count, rank)
    from awx_transactions
    where
        approved_count > 0 and status = 'approved'
        or (approved_count = 0 and rank = 1)
),

nium as (
    select *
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
        cu.contractor_id as worker_id,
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
        exp.profile_id is not null as is_expense_card,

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
        left join {{ ref('stg_deel_expense_cards__employees') }} as exp
            on cu.contractor_id = exp.profile_id
)

select *
from final
