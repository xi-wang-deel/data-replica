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
        total_cash_eod_fx::float as total_cash_eod_fx,
        exotic_currency_accounts::float as exotic_currency_accounts,
        exotic_currency_accounts_eod_fx::float as exotic_currency_accounts_eod_fx,
        notional_pool_accounts::float as notional_pool_accounts,
        notional_pool_accounts_eod_fx::float as notional_pool_accounts_eod_fx,
        short_term_investments::float as short_term_investments,
        short_term_investments_eod_fx::float as short_term_investments_eod_fx,
        medium_long_term_investments::float as medium_long_term_investments,
        medium_long_term_investments_eod_fx::float as medium_long_term_investments_eod_fx,
        global_bank_payin_accounts::float as global_bank_payin_accounts,
        global_bank_payin_accounts_eod_fx::float as global_bank_payin_accounts_eod_fx,
        global_bank_payout_accounts::float as global_bank_payout_accounts,
        global_bank_payout_accounts_eod_fx::float as global_bank_payout_accounts_eod_fx,
        local_bank_accounts::float as local_bank_accounts,
        local_bank_accounts_eod_fx::float as local_bank_accounts_eod_fx,
        psp_accounts::float as psp_accounts,
        psp_accounts_eod_fx::float as psp_accounts_eod_fx,
        fbo_accounts::float as fbo_accounts,
        fbo_accounts_eod_fx::float as fbo_accounts_eod_fx,
        corporate_accounts::float as corporate_accounts,
        corporate_accounts_eod_fx::float as corporate_accounts_eod_fx,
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
        liabilities_expected_payouts_usd,
        liabilities_monthly_expected_payouts_usd,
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
        amount_usd

    from treasury_liquidity
        unpivot (amount_usd for entity_name in (
            total_cash,
            total_cash_eod_fx,
            exotic_currency_accounts,
            exotic_currency_accounts_eod_fx,
            notional_pool_accounts,
            notional_pool_accounts_eod_fx,
            short_term_investments,
            short_term_investments_eod_fx,
            medium_long_term_investments,
            medium_long_term_investments_eod_fx,
            global_bank_payin_accounts,
            global_bank_payin_accounts_eod_fx,
            global_bank_payout_accounts,
            global_bank_payout_accounts_eod_fx,
            local_bank_accounts,
            local_bank_accounts_eod_fx,
            psp_accounts,
            psp_accounts_eod_fx,
            fbo_accounts,
            fbo_accounts_eod_fx,
            corporate_accounts,
            corporate_accounts_eod_fx,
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
            liabilities_expected_payouts_usd,
            liabilities_monthly_expected_payouts_usd,
            deposit_in,
            deposit_out,
            deposit_usd_running_bal,
            ic_balance_usd,
            manual_adjustment_amount_usd
        ))
),

liquidity_with_eod_fx as (
    select
        l.date,
        l.is_month_last_day_or_now,
        replace(l.entity_name, '_EOD_FX', '') as entity_name,

        -- Amount USD with balance FX
        sum(iff(l.entity_name like '%_EOD_FX', 0, l.amount_usd)) as amount_usd,
        sum(case
            when (l.entity_name like 'BAL_DIFF%' or l.entity_name = 'MANUAL_ADJUSTMENT_AMOUNT_USD') then amount_usd
            when
                l.entity_name in (
                    'GP_EXPECTED_PAYOUTS_USD',
                    'GP_MONTHLY_EXPECTED_PAYOUTS_USD',
                    'EOR_EXPECTED_PAYOUTS_USD',
                    'EOR_MONTHLY_EXPECTED_PAYOUTS_USD',
                    'GP_USD_AMOUNT_OUT',
                    'EOR_USD_AMOUNT_OUT',
                    'TMS_AP_USD_AMOUNT_OUT',
                    'TMS_AP_USD_MONTHLY_AMOUNT_OUT',
                    'LIABILITIES_EXPECTED_PAYOUTS_USD',
                    'LIABILITIES_MONTHLY_EXPECTED_PAYOUTS_USD',
                    'CONTRACTOR_USD_AMOUNT_OUT',
                    'DEPOSIT_USD_RUNNING_BAL',
                    'DEPOSIT_OUT',
                    'IC_BALANCE_USD',
                    'TMS_TAXES_AND_EXP_USD_AMOUNT_OUT'
                )
                then (-1 * abs(l.amount_usd)) - 0.01
            when l.entity_name like '%_EOD_FX' then 0
            else abs(l.amount_usd)
        end) as amount_with_sign_usd,

        -- Amount USD with TMS EOD FX
        sum(iff(l.entity_name in (
            'TOTAL_CASH',
            'EXOTIC_CURRENCY_ACCOUNTS',
            'NOTIONAL_POOL_ACCOUNTS',
            'SHORT_TERM_INVESTMENTS',
            'MEDIUM_LONG_TERM_INVESTMENTS',
            'GLOBAL_BANK_PAYIN_ACCOUNTS',
            'GLOBAL_BANK_PAYOUT_ACCOUNTS',
            'LOCAL_BANK_ACCOUNTS',
            'PSP_ACCOUNTS',
            'FBO_ACCOUNTS',
            'CORPORATE_ACCOUNTS'
        ), 0, l.amount_usd)) as amount_eod_fx_usd,
        sum(case
            when (l.entity_name like 'BAL_DIFF%' or l.entity_name = 'MANUAL_ADJUSTMENT_AMOUNT_USD') then amount_usd
            when
                l.entity_name in (
                    'GP_EXPECTED_PAYOUTS_USD',
                    'GP_MONTHLY_EXPECTED_PAYOUTS_USD',
                    'EOR_EXPECTED_PAYOUTS_USD',
                    'EOR_MONTHLY_EXPECTED_PAYOUTS_USD',
                    'GP_USD_AMOUNT_OUT',
                    'EOR_USD_AMOUNT_OUT',
                    'TMS_AP_USD_AMOUNT_OUT',
                    'TMS_AP_USD_MONTHLY_AMOUNT_OUT',
                    'LIABILITIES_EXPECTED_PAYOUTS_USD',
                    'LIABILITIES_MONTHLY_EXPECTED_PAYOUTS_USD',
                    'CONTRACTOR_USD_AMOUNT_OUT',
                    'DEPOSIT_USD_RUNNING_BAL',
                    'DEPOSIT_OUT',
                    'IC_BALANCE_USD',
                    'TMS_TAXES_AND_EXP_USD_AMOUNT_OUT'
                )
                then (-1 * abs(l.amount_usd)) - 0.01
            when l.entity_name in (
                'TOTAL_CASH',
                'EXOTIC_CURRENCY_ACCOUNTS',
                'NOTIONAL_POOL_ACCOUNTS',
                'SHORT_TERM_INVESTMENTS',
                'MEDIUM_LONG_TERM_INVESTMENTS',
                'GLOBAL_BANK_PAYIN_ACCOUNTS',
                'GLOBAL_BANK_PAYOUT_ACCOUNTS',
                'LOCAL_BANK_ACCOUNTS',
                'PSP_ACCOUNTS',
                'FBO_ACCOUNTS',
                'CORPORATE_ACCOUNTS'
            ) then 0
            else abs(l.amount_usd)
        end) as amount_eod_fx_with_sign_usd

    from treasury_liquidity_unpivot as l
    group by all
),

-- liabilities or assets
liquidity_booleans as (
    select *,
        iff(entity_name in (
            'NOTIONAL_POOL_ACCOUNTS',
            'PSP_ACCOUNTS',
            'SHORT_TERM_INVESTMENTS',
            'GLOBAL_BANK_PAYOUT_ACCOUNTS',
            'GLOBAL_BANK_PAYIN_ACCOUNTS',
            'LOCAL_BANK_ACCOUNTS',
            'MANUAL_ADJUSTMENT_AMOUNT_USD',
            'CORPORATE_ACCOUNTS',
            'FBO_ACCOUNTS',
            'PENDING_INVOICE_PAYMENTS_USD',
            'MEDIUM_LONG_TERM_INVESTMENTS'
        ), true, false) as is_assets,

        -- liabilities or assets
        iff(entity_name in (
            'EOR_MONTHLY_EXPECTED_PAYOUTS_USD',
            'GP_MONTHLY_EXPECTED_PAYOUTS_USD',
            'LIABILITIES_MONTHLY_EXPECTED_PAYOUTS_USD',
            'IC_BALANCE_USD',
            'DEPOSIT_USD_RUNNING_BAL'
        ), true, false) as is_liabilities,

        -- liquidity equation to identify assets and liabilities
        iff(is_assets = true or is_liabilities = true, true, false) as is_liquidity_equation

    from liquidity_with_eod_fx
),

final as (
    select
        -- IDs
        -- Strings
        {{ dbt_utils.generate_surrogate_key(['date', 'entity_name']) }} as unique_key,
        entity_name,

        -- Numerics
        amount_usd,
        amount_with_sign_usd,
        amount_eod_fx_usd,
        amount_eod_fx_with_sign_usd,

        -- Booleans
        is_month_last_day_or_now,
        is_assets,
        is_liabilities,
        is_liquidity_equation,

        -- Dates
        date

        -- Timestamps
        -- Semi-structured data

    from liquidity_booleans
)

select * from final
