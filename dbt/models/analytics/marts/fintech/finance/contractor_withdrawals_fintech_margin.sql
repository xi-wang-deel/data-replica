-- contractor_withdrawals_fintech_margin.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        unique_key,
        withdrawal_id,
        transaction_id,
        contractor_profile_id,
        tms_financial_transaction_id,
        tms_reconciliation_id,
        tms_financial_account_id,
        payment_id,
        card_transaction_id,

        -- Strings
        payment_method,
        type,
        withdrawal_custom_payment_method,
        withdrawal_country,
        status,
        tms_provider_name,
        payment_provider_name,
        initial_withdrawal_currency,
        tms_reconciliation_type,
        final_withdrawal_currency,
        cashout_currency,

        -- Numerics
        initial_withdrawal_amount,
        db_initial_withdrawal_amount_usd,
        initial_withdrawal_amount_usd,
        fx_payout_spread_revenue,
        fx_payout_spread_revenue_usd,
        payout_exchange_fixed_revenue,
        payout_exchange_fixed_revenue_usd,
        payout_exchange_variable_revenue,
        payout_exchange_variable_revenue_usd,
        provider_fixed_revenue,
        provider_fixed_revenue_usd,
        provider_variable_revenue,
        provider_variable_revenue_usd,
        transfer_wise_fee_revenue,
        transfer_wise_fee_revenue_usd,
        provider_cross_border_revenue,
        provider_cross_border_revenue_usd,
        calculated_exchanged_variable_pct,
        deel_cards_new_revenue_usd,
        deel_card_delivery_revenue_usd,
        fx_deel_cards_revenue_usd,
        payment_platform_conversion_applied_rate,
        payment_platform_conversion_live_rate,
        calculated_deel_variable_fx_spread_pct,
        final_withdrawal_amount,
        final_withdrawal_amount_usd,
        provider_applied_rate,
        total_cashout_lc,
        total_cashout_usd,
        tms_conversion_live_rate,
        provider_live_rate,
        tms_provider_fixed_fee,
        tms_provider_fixed_fee_usd,
        tms_provider_tax_fee,
        tms_provider_tax_fee_usd,
        is_provider_running_fx_conversion,
        provider_fx_spread_fee,
        calculated_provider_variable_fx_spread_pct,
        provider_fx_fee_diff_live_rate,
        impact_diff_rate_platform_vs_tms,
        fintech_revenue_usd,
        impact_revaluation_fintech_revenue_usd,
        fintech_cost_usd,
        fintech_margin_usd,
        db_fintech_revenue_reconciliation_usd,
        fintech_revenue_reconciliation_usd,
        fintech_cost_reconciliation_usd,
        final_cash_gap_reconciliation_usd,
        -- Booleans
        tms_is_reconciled,
        is_internal_deel_contractor,
        is_deel_card,
        is_duplicated_withdrawal,
        -- Dates

        -- Timestamps
        payment_created_at,
        withdrawal_created_at,
        withdrawal_paid_at,
        cards_transaction_created_at,
        tms_transaction_date,
        reconciled_at,
        _fivetran_synced
    from {{ ref('int_contractor_withdrawals_fintech_margin') }}
)

select *
from final
