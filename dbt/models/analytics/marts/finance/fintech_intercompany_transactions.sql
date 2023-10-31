-- fintech_intercompany_transactions.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with buyer as (
    select
        recon.reconciliation_id,
        trans.financial_account_id as buyer_account,
        trans.financial_transaction_id as buyer_tms_transaction_id,
        trans.provider as buyer_provider,
        trans.currency as buyer_currency,
        trans.amount as buyer_amount,
        trans.usd_amount as buyer_amount_usd,
        trans.fee as buyer_fixed_fee_lc,
        trans.provider_rate as buyer_provider_rate,
        trans.market_fx_rate as buyer_market_fx_rate,
        trans.counter_party_amount as buyer_counter_party_amount,
        trans.description as buyer_description,
        trans.account_no as buyer_account_no,
        accou.name as buyer_account_name,
        tc.type as buyer_currency_type,
        trans.created_at,
        trans.direction,
        le.treasury_legal_entity_id as buyer_legal_entity_id,
        le.display_name as buyer_display_name,
        le.legal_name as buyer_name
    from {{ ref('stg_deel_treasury__financial_transactions') }} as trans
        left join {{ ref('stg_deel_treasury__reconciliations') }} as recon
            on trans.reconciliation_id = recon.reconciliation_id
        left join {{ ref('stg_deel_treasury__accounts') }} as accou
            on trans.financial_account_id = accou.financial_account_id
        left join {{ ref('stg_deel_treasury__legal_entities') }} as le
            on accou.treasury_legal_entity_id = le.treasury_legal_entity_id
        left join {{ ref('stg_deel_treasury__currencies') }} as tc
            on accou.currency_id = tc.currency_id
    where
        recon.type in ('Inter-Account', 'Inter-Company')
        and recon.receiver_id is not null
        and trans.direction = 'OUTGOING'
        and trans.financial_account_id not in ('9')
),

receiver as (
    select
        recon.reconciliation_id,
        recon.receiver_id,
        recon.type,
        trans.description as receiver_description,
        trans.provider as receiver_provider,
        trans.financial_account_id as receiver_account,
        trans.financial_transaction_id as receiver_tms_transaction_id,
        trans.currency as receiver_currency,
        trans.amount as receiver_amount,
        trans.usd_amount as receiver_amount_usd,
        trans.fee as receiver_fixed_fee_lc,
        trans.account_no as receiver_account_no,
        accou.name as receiver_account_name,
        tc.type as receiver_currency_type,
        trans.created_at,
        le.treasury_legal_entity_id as receiver_legal_entity_id,
        le.display_name as receiver_display_name,
        le.legal_name as receiver_name
    from {{ ref('stg_deel_treasury__financial_transactions') }} as trans
        left join {{ ref('stg_deel_treasury__reconciliations') }} as recon
            on trans.reconciliation_id = recon.receiver_id
        left join {{ ref('stg_deel_treasury__accounts') }} as accou
            on trans.financial_account_id = accou.financial_account_id
        left join {{ ref('stg_deel_treasury__legal_entities') }} as le
            on accou.treasury_legal_entity_id = le.treasury_legal_entity_id
        left join {{ ref('stg_deel_treasury__currencies') }} as tc
            on accou.currency_id = tc.currency_id
    where
        recon.type in ('Inter-Account', 'Inter-Company')
        and recon.receiver_id is not null
        and trans.direction = 'INCOMING'
        and trans.financial_account_id not in ('9')
),

final as (
    select
        -- IDs
        {{ dbt_utils.surrogate_key(['buyer.buyer_tms_transaction_id', 'receiver.receiver_tms_transaction_id']) }}
            as intercompany_transaction_id,
        buyer.buyer_tms_transaction_id,
        receiver.receiver_tms_transaction_id,
        -- Strings
        buyer.buyer_account_name,
        buyer.buyer_currency_type,
        buyer.buyer_provider,
        buyer.buyer_account,
        buyer.buyer_description,
        buyer.buyer_legal_entity_id,
        buyer.buyer_display_name,
        buyer.buyer_name,
        receiver.receiver_account_name,
        receiver.receiver_currency_type,
        receiver.receiver_provider,
        receiver.receiver_account,
        receiver.receiver_description,
        receiver.receiver_legal_entity_id,
        receiver.receiver_display_name,
        receiver.receiver_name,
        case when substr(receiver.receiver_account_name, 0, 4) = 'Wise' or substr(buyer.buyer_account_name, 0, 4) = 'Wise' then 'Yes' else 'No'
        end as is_wise,
        buyer.buyer_currency,
        receiver.receiver_currency,
        -- Numerics
        buyer.buyer_amount,
        buyer.buyer_amount_usd,
        receiver.receiver_amount,
        receiver.receiver_amount_usd,
        buyer.buyer_fixed_fee_lc,
        round(buyer.buyer_fixed_fee_lc * (buyer.buyer_amount_usd / buyer.buyer_amount), 2) as buyer_fixed_fee_usd,
        receiver.receiver_fixed_fee_lc,
        round(receiver.receiver_fixed_fee_lc * (receiver.receiver_amount_usd / receiver.receiver_amount), 2) as receiver_fixed_fee_usd,
        iff(buyer.buyer_currency = receiver.receiver_currency, 1, 0) as bool_is_currency_buyer_receiver_the_same,
        buyer.buyer_amount / buyer.buyer_amount_usd as tms_live_rate_buyer_currency_usd,
        receiver.receiver_amount / receiver.receiver_amount_usd as tms_live_rate_receiver_currency_usd,
        tms_live_rate_receiver_currency_usd / tms_live_rate_buyer_currency_usd as tms_live_rate_buyer_receiver,
        round(iff(
            buyer.buyer_currency = receiver.receiver_currency,
            (buyer.buyer_amount - receiver.receiver_amount) / tms_live_rate_receiver_currency_usd,
            (tms_live_rate_buyer_receiver * (buyer.buyer_amount - buyer.buyer_fixed_fee_lc))
            - (receiver.receiver_amount + receiver.receiver_fixed_fee_lc)
        )) as conversion_fx_impact_receiver_lc,
        conversion_fx_impact_receiver_lc * (1 / tms_live_rate_receiver_currency_usd) as conversion_fx_impact_receiver_usd,
        iff(
            buyer.buyer_currency = receiver.receiver_currency,
            1,
            (receiver.receiver_amount + receiver.receiver_fixed_fee_lc) / (buyer.buyer_amount - buyer.buyer_fixed_fee_lc)
        ) as recalculated_provider_fx_rate,
        round(iff(
            buyer.buyer_currency = receiver.receiver_currency,
            (buyer.buyer_amount - receiver.receiver_amount) / tms_live_rate_receiver_currency_usd,
            buyer.buyer_amount_usd - receiver.receiver_amount_usd
        ), 2) as total_costs_usd,
        round((total_costs_usd - buyer_fixed_fee_usd - receiver_fixed_fee_usd - conversion_fx_impact_receiver_usd), 4) as unrec_amount_usd,
        -- Booleans

        -- Dates
        buyer.created_at as buyer_created_at,
        receiver.created_at as receiver_created_at
        -- Timestamps
        -- Semi-structured data
    from buyer
        left join receiver
            on buyer.reconciliation_id = receiver.reconciliation_id
)

select *
from final
