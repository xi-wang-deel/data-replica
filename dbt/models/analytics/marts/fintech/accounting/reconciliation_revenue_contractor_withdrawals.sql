-- reconciliation_revenue_contractor_withdrawals

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        reconciliation_id,
        withdrawal_id,
        journal_entry_id,

        -- Strings
        deel_platform_type,
        source,
        match_case_description,

        -- Numerics
        fintech_revenue_reconciliation_usd,
        fintech_revenue_lc,
        fintech_revenue_usd,
        ns_amount_lc,
        ns_amount_usd,
        diff_lc,
        diff_usd,

        payout_variable_lc,
        payout_variable_usd,
        payout_fixed_lc,
        payout_fixed_usd,
        payout_fx_spread_lc,
        payout_fx_spread_usd,
        payout_cross_border_lc,
        payout_cross_border_usd,
        ns_payout_variable_lc,
        ns_payout_variable_usd,
        ns_payout_fixed_lc,
        ns_payout_fixed_usd,
        ns_payout_fx_spread_lc,
        ns_payout_fx_spread_usd,
        ns_payout_cross_border_lc,
        ns_payout_cross_border_usd,
        diff_payout_variable_usd,
        diff_payout_fixed_usd,
        diff_payout_fx_spread_usd,
        diff_payout_cross_border_usd,
        -- Booleans
        is_date_match,
        is_variable_amount_consistent,
        is_fixed_amount_consistent,
        is_fx_spread_amount_consistent,
        is_cross_border_amount_consistent,
        is_all_gl_amount_consistent,
        is_match_amount_consistent,
        is_amount_consistent,
        -- Dates
        ns_transaction_date,
        -- Timestamps
        tms_transaction_created_at,
        withdrawal_created_at

    from {{ ref('int_netsuite_reconciliation_revenue_contractor_withdrawals') }}
)

select *
from final
