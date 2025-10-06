-- int_fintech_intercompany_transactions

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with buyer as (
    select
        recon.reconciliation_id,
        recon.type as buyer_type,
        array_agg(distinct trans.financial_transaction_id) as buyer_tms_transaction_id_array,
        buyer_tms_transaction_id_array[0]::string as buyer_tms_transaction_id,

        array_agg(distinct accou.treasury_legal_entity_id) as buyer_legal_entity_id_array,
        buyer_legal_entity_id_array[0]::string as buyer_legal_entity_id,

        array_agg(distinct trans.provider) as buyer_provider_array,
        buyer_provider_array[0]::string as buyer_provider,

        array_agg(distinct trans.currency) as buyer_currency_array,
        buyer_currency_array[0]::string as buyer_currency,

        array_agg(distinct accou.financial_account_id) as buyer_financial_account_id_array,
        buyer_financial_account_id_array[0]::string as buyer_financial_account_id,

        array_agg(distinct accou.name) as buyer_account_name_array,
        array_agg(accou.name)[0]::string as buyer_account_name,

        accou.currency_type as buyer_currency_type,

        array_size(buyer_tms_transaction_id_array) > 1 as is_buyer_multi_transaction,
        array_size(buyer_currency_array) > 1 as is_buyer_multi_currency_transaction,
        array_size(buyer_account_name_array) > 1 as is_buyer_multi_account,
        array_size(buyer_legal_entity_id_array) > 1 as is_buyer_multi_entity,

        iff(is_buyer_multi_currency_transaction, sum(trans.usd_amount), sum(trans.amount)) as buyer_amount,
        sum(trans.usd_amount) as buyer_amount_usd,
        sum(trans.fee) as buyer_fixed_fee_lc,
        min(trans.created_at) as created_at

    from {{ ref('int_treasury_transactions') }} as trans
        left join {{ ref('int_treasury_reconciliations') }} as recon
            on trans.reconciliation_id = recon.reconciliation_id
        left join {{ ref('int_treasury_account') }} as accou
            on trans.financial_account_id = accou.financial_account_id
    where
        recon.type in ('Inter-Account', 'Inter-Company')
        and recon.receiver_id is not null
        and trans.direction = 'OUTGOING'
    group by all
),

receiver as (
    select
        recon.reconciliation_id,
        recon.type as receiver_type,
        array_agg(distinct trans.financial_transaction_id) as receiver_tms_transaction_id_array,
        receiver_tms_transaction_id_array[0]::string as receiver_tms_transaction_id,

        array_agg(distinct accou.treasury_legal_entity_id) as receiver_legal_entity_id_array,
        receiver_legal_entity_id_array[0]::string as receiver_legal_entity_id,

        array_agg(distinct trans.provider) as receiver_provider_array,
        receiver_provider_array[0]::string as receiver_provider,

        array_agg(distinct trans.currency) as receiver_currency_array,
        receiver_currency_array[0]::string as receiver_currency,

        array_agg(distinct accou.financial_account_id) as receiver_financial_account_id_array,
        receiver_financial_account_id_array[0]::string as receiver_financial_account_id,

        array_agg(distinct accou.name) as receiver_account_name_array,
        receiver_account_name_array[0]::string as receiver_account_name,

        array_size(receiver_tms_transaction_id_array) > 1 as is_receiver_multi_transaction,
        array_size(receiver_currency_array) > 1 as is_receiver_multi_currency_transaction,
        array_size(receiver_account_name_array) > 1 as is_receiver_multi_account,
        array_size(receiver_legal_entity_id_array) > 1 as is_receiver_multi_entity,

        iff(is_receiver_multi_currency_transaction, sum(trans.usd_amount), sum(trans.amount)) as buyer_amount,
        sum(trans.amount) as receiver_amount,
        sum(trans.usd_amount) as receiver_amount_usd,
        sum(trans.fee) as receiver_fixed_fee_lc,
        min(trans.created_at) as created_at

    from {{ ref('int_treasury_transactions') }} as trans
        left join {{ ref('int_treasury_reconciliations') }} as recon
            on trans.reconciliation_id = recon.receiver_id
        left join {{ ref('int_treasury_account') }} as accou
            on trans.financial_account_id = accou.financial_account_id
    where
        recon.type in ('Inter-Account', 'Inter-Company')
        and recon.receiver_id is not null
        and trans.direction = 'INCOMING'
    group by all
),

intercompany_joined as (
    select
        -- IDs
        buyer.reconciliation_id as buyer_reconciliation_id,
        receiver.reconciliation_id as receiver_reconciliation_id,
        buyer.buyer_tms_transaction_id,
        receiver.receiver_tms_transaction_id,
        buyer.buyer_legal_entity_id,
        receiver.receiver_legal_entity_id,
        buyer.buyer_financial_account_id,
        receiver.receiver_financial_account_id,
        -- Strings
        buyer.buyer_account_name,
        receiver.receiver_account_name,
        buyer.buyer_currency_type,
        buyer.buyer_provider,
        receiver.receiver_provider,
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

        buyer.buyer_amount / buyer.buyer_amount_usd as tms_live_rate_buyer_currency_usd,
        receiver.receiver_amount / receiver.receiver_amount_usd as tms_live_rate_receiver_currency_usd,
        tms_live_rate_receiver_currency_usd / tms_live_rate_buyer_currency_usd as tms_live_rate_buyer_receiver,
        -- Booleans
        coalesce(substr(receiver.receiver_account_name, 0, 4) = 'Wise' or substr(buyer.buyer_account_name, 0, 4) = 'Wise', false) as is_wise,
        buyer.buyer_currency = receiver.receiver_currency
        and buyer.is_buyer_multi_currency_transaction
        and receiver.is_receiver_multi_currency_transaction = false as is_currency_buyer_receiver_the_same,
        buyer.is_buyer_multi_transaction,
        receiver.is_receiver_multi_transaction,
        buyer.is_buyer_multi_currency_transaction,
        receiver.is_receiver_multi_currency_transaction,
        buyer.is_buyer_multi_account,
        receiver.is_receiver_multi_account,
        buyer.is_buyer_multi_entity,
        receiver.is_receiver_multi_entity,

        -- Dates
        buyer.created_at as buyer_created_at,
        receiver.created_at as receiver_created_at,
        -- Timestamps
        -- Semi-structured data
        buyer.buyer_tms_transaction_id_array,
        receiver.receiver_tms_transaction_id_array,
        buyer.buyer_currency_array,
        receiver.receiver_currency_array,
        buyer.buyer_account_name_array,
        receiver.receiver_account_name_array,
        buyer.buyer_provider_array,
        receiver.receiver_provider_array,
        buyer.buyer_legal_entity_id_array,
        receiver.receiver_legal_entity_id_array,
        buyer.buyer_financial_account_id_array,
        receiver.receiver_financial_account_id_array

    from buyer
        left join receiver
            on buyer.reconciliation_id = receiver.reconciliation_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['buyer_reconciliation_id', 'receiver_reconciliation_id']) }}
            as unique_key,
        buyer_reconciliation_id,
        receiver_reconciliation_id,
        buyer_tms_transaction_id,
        receiver_tms_transaction_id,
        buyer_financial_account_id,
        receiver_financial_account_id,
        -- Strings
        buyer_account_name,
        buyer_currency_type,
        buyer_provider,
        buyer_legal_entity_id,
        receiver_provider,
        receiver_legal_entity_id,
        buyer_currency,
        receiver_currency,
        -- Numerics
        buyer_amount,
        buyer_amount_usd,
        receiver_amount,
        receiver_amount_usd,
        buyer_fixed_fee_lc,
        buyer_fixed_fee_usd,
        receiver_fixed_fee_lc,
        receiver_fixed_fee_usd,
        tms_live_rate_buyer_currency_usd,
        tms_live_rate_receiver_currency_usd,
        tms_live_rate_buyer_receiver,
        round(iff(
            is_currency_buyer_receiver_the_same = true,
            0,
            (tms_live_rate_buyer_receiver * (buyer_amount - buyer_fixed_fee_lc))
            - (receiver_amount + receiver_fixed_fee_lc)
        )) as conversion_fx_impact_receiver_lc,
        conversion_fx_impact_receiver_lc * (1 / tms_live_rate_receiver_currency_usd) as conversion_fx_impact_receiver_usd,
        iff(
            is_currency_buyer_receiver_the_same = true,
            1,
            (receiver_amount + receiver_fixed_fee_lc) / nullif(buyer_amount - buyer_fixed_fee_lc, 0)
        ) as recalculated_provider_fx_rate,
        round(iff(
            is_currency_buyer_receiver_the_same = true,
            (buyer_amount - receiver_amount) / tms_live_rate_receiver_currency_usd,
            buyer_amount_usd - receiver_amount_usd
        ), 2) as total_costs_usd,
        round((total_costs_usd - buyer_fixed_fee_usd - receiver_fixed_fee_usd - conversion_fx_impact_receiver_usd), 4) as unrec_amount_usd,
        -- Booleans
        is_wise,
        is_currency_buyer_receiver_the_same,
        is_buyer_multi_transaction,
        is_receiver_multi_transaction,
        is_buyer_multi_currency_transaction,
        is_receiver_multi_currency_transaction,
        is_buyer_multi_account,
        is_receiver_multi_account,
        is_buyer_multi_entity,
        is_receiver_multi_entity,

        -- Dates
        buyer_created_at,
        receiver_created_at,
        -- Timestamps
        -- Semi-structured data
        buyer_tms_transaction_id_array,
        receiver_tms_transaction_id_array,
        buyer_currency_array,
        receiver_currency_array,
        buyer_account_name_array,
        receiver_account_name_array,
        buyer_provider_array,
        receiver_provider_array,
        buyer_legal_entity_id_array,
        receiver_legal_entity_id_array,
        buyer_financial_account_id_array,
        receiver_financial_account_id_array
    from intercompany_joined
)

select *
from final
