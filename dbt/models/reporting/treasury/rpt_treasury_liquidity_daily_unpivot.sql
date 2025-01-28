-- rpt_treasury_liquidity_daily_unpivot

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
) }}

with treasury_liquidity as (
    select
        date,
        is_month_last_day_or_now,
        total_cash::float as total_cash,
        exotic_currency_accounts::float as exotic_currency_accounts,
        notional_pool_accounts::float as notional_pool_accounts,
        short_term_investments::float as short_term_investments,
        medium_long_term_investments::float as medium_long_term_investments,
        global_bank_payin_accounts::float as global_bank_payin_accounts,
        global_bank_payout_accounts::float as global_bank_payout_accounts,
        local_bank_accounts::float as local_bank_accounts,
        psp_accounts::float as psp_accounts,
        fbo_accounts::float as fbo_accounts,
        corporate_accounts::float as corporate_accounts,
        bal_diff_total_cash,
        bal_diff_notional_pool_accounts,
        bal_diff_short_term_investments,
        bal_diff_medium_long_term_investments,
        bal_diff_global_bank_payin_accounts,
        bal_diff_global_bank_payout_accounts,
        bal_diff_local_bank_accounts,
        bal_diff_psp_accounts,
        bal_diff_fbo_accounts,
        bal_diff_corporate_accounts,
        bal_diff_total_cash_base,
        pending_invoice_payments_usd::float as pending_invoice_payments_usd,
        eor_expected_payouts_usd,
        eor_monthly_expected_payouts_usd,
        gp_expected_payouts_usd,
        gp_monthly_expected_payouts_usd,
        eor_usd_amount_out,
        contractor_usd_amount_out,
        gp_usd_amount_out,
        tms_taxes_and_exp_usd_amount_out,
        tms_ap_usd_amount_out,
        tms_ap_usd_monthly_amount_out,
        deposit_in,
        deposit_out,
        deposit_usd_running_bal,
        ic_balance_usd::float as ic_balance_usd,
        manual_adjustment_amount_usd::float as manual_adjustment_amount_usd

    from {{ ref('rpt_treasury_liquidity_daily') }}
),

treasury_liquidity_unpivot as (
    select
        date,
        is_month_last_day_or_now,
        entity_name,
        amount_usd,
        iff(entity_name in ('DEPOSIT_USD_RUNNING_BAL',
            'PENDING_INVOICE_PAYMENTS_USD',
            'NOTIONAL_POOL_ACCOUNTS',
            'PSP_ACCOUNTS',
            'SHORT_TERM_INVESTMENTS',
            'MEDIUM_LONG_TERM_INVESTMENTS',
            'IC_BALANCE_USD',
            'GP_MONTHLY_EXPECTED_PAYOUTS_USD',
            'EOR_MONTHLY_EXPECTED_PAYOUTS_USD',
            'TMS_AP_USD_MONTHLY_AMOUNT_OUT',
            'FBO_ACCOUNTS',
            'GLOBAL_BANK_PAYIN_ACCOUNTS',
            'GLOBAL_BANK_PAYOUT_ACCOUNTS',
            'MANUAL_ADJUSTMENT_AMOUNT_USD',
            'CORPORATE_ACCOUNTS'), true, false) as is_entity_in_liquidity_equation,
        case
            when (entity_name like 'BAL_DIFF%' or entity_name = 'MANUAL_ADJUSTMENT_AMOUNT_USD') then amount_usd
            when
                entity_name in (
                    'NOTIONAL_POOL_ACCOUNTS',
                    'SHORT_TERM_INVESTMENTS',
                    'MEDIUM_LONG_TERM_INVESTMENTS',
                    'PSP_ACCOUNTS',
                    'FBO_ACCOUNTS',
                    'CORPORATE_ACCOUNTS',
                    'PENDING_INVOICE_PAYMENTS_USD'
                )
                then abs(amount_usd)
            when
                entity_name in (
                    'GP_EXPECTED_PAYOUTS_USD',
                    'GP_MONTHLY_EXPECTED_PAYOUTS_USD',
                    'EOR_EXPECTED_PAYOUTS_USD',
                    'EOR_MONTHLY_EXPECTED_PAYOUTS_USD',
                    'GP_USD_AMOUNT_OUT',
                    'EOR_USD_AMOUNT_OUT',
                    'TMS_AP_USD_AMOUNT_OUT',
                    'TMS_AP_USD_MONTHLY_AMOUNT_OUT',
                    'CONTRACTOR_USD_AMOUNT_OUT',
                    'DEPOSIT_USD_RUNNING_BAL',
                    'DEPOSIT_OUT',
                    'IC_BALANCE_USD',
                    'TMS_TAXES_AND_EXP_USD_AMOUNT_OUT'
                )
                then (-1 * abs(amount_usd)) - 0.01
            else abs(amount_usd)
        end as amount_with_sign_usd

    from treasury_liquidity
        unpivot (amount_usd for entity_name in (
            total_cash,
            exotic_currency_accounts,
            notional_pool_accounts,
            short_term_investments,
            medium_long_term_investments,
            global_bank_payin_accounts,
            global_bank_payout_accounts,
            local_bank_accounts,
            psp_accounts,
            fbo_accounts,
            corporate_accounts,
            bal_diff_total_cash,
            bal_diff_notional_pool_accounts,
            bal_diff_short_term_investments,
            bal_diff_medium_long_term_investments,
            bal_diff_local_bank_accounts,
            bal_diff_global_bank_payin_accounts,
            bal_diff_global_bank_payout_accounts,
            bal_diff_psp_accounts,
            bal_diff_fbo_accounts,
            bal_diff_corporate_accounts,
            bal_diff_total_cash_base,
            pending_invoice_payments_usd,
            eor_expected_payouts_usd,
            eor_monthly_expected_payouts_usd,
            gp_expected_payouts_usd,
            gp_monthly_expected_payouts_usd,
            eor_usd_amount_out,
            contractor_usd_amount_out,
            gp_usd_amount_out,
            tms_taxes_and_exp_usd_amount_out,
            tms_ap_usd_amount_out,
            tms_ap_usd_monthly_amount_out,
            deposit_in,
            deposit_out,
            deposit_usd_running_bal,
            ic_balance_usd,
            manual_adjustment_amount_usd
        ))
),

final as (
    select
        -- IDs
        -- Strings
        entity_name,

        -- Numerics
        amount_usd,
        amount_with_sign_usd,

        -- Booleans
        is_month_last_day_or_now,
        is_entity_in_liquidity_equation,

        -- Dates
        date

        -- Timestamps
        -- Semi-structured data

    from treasury_liquidity_unpivot
)

select * from final
