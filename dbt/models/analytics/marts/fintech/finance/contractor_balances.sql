-- contractor_balances

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        transaction_id,
        profile_id,
        advance_id,
        contract_id,

        -- Strings
        email,
        admin_link_to_profile,
        transaction_type,
        transaction_subtype,
        transaction_currency,
        contract_contractor_type,

        -- Numerics
        amount_local_currency,
        amount_usd,
        cumulative_sum_amount_local_currency,
        cumulative_sum_amount_usd,
        deel_cumulative_sum_amount_local_currency,
        deel_cumulative_sum_amount_usd,
        negative_local_currency_balance_occurrence_counter,
        consecutively_negative_balance_in_days,
        blocked_for_days,
        amount_diff,

        -- Booleans
        is_current_balance,
        is_eod_balance,
        is_subledger_transaction,
        is_contractor_blocked,
        is_trading_company,
        is_deel_internal,
        is_withdrawal_status_not_paid_or_cancelled,
        has_currently_active_contract,
        currently_active_contract_oids, -- String field, but logically belongs here
        is_deel_shield,
        is_early_payout_revenue,
        is_funding_transaction,
        is_payout_client_refund,
        is_invoice,
        is_deel_advance,
        is_payin_contractor_refund,
        is_paired_margin_model,
        is_paired_transaction,
        is_amount_consistent,

        -- Dates

        -- Timestamps
        created_at,
        paid_at,
        accounting_transaction_at,
        profile_blocked_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ ref('int_contractor_balances') }}
)

select *
from final
