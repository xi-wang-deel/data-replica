-- rpt_treasury_liquidity_unpivot.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    enabled = false,
    schema = 'treasury',
    tags = ['hourly']
) }}

with treasury_liquidity as (
    select
        month,
        total_cash::float as total_cash,
        exotic_currency_accounts::float as exotic_currency_accounts,
        notional_pool_accounts::float as notional_pool_accounts,
        short_term_investments::float as short_term_investments,
        medium_long_term_investments::float as medium_long_term_investments,
        local_bank_accounts::float as local_bank_accounts,
        psp_accounts::float as psp_accounts,
        pending_invoice_payments_usd::float as pending_invoice_payments_usd,
        expected_eor_payouts_usd,
        eor_usd_amount_out,
        contractor_usd_amount_out,
        expected_gp_payouts_usd,
        gp_usd_amount_out,
        tms_taxes_and_exp_usd_amount_out,
        tms_ap_usd_amount_out,
        deposit_in,
        deposit_out,
        deposit_usd_running_bal,
        ic_debt::float as ic_debt

    from {{ ref('rpt_treasury_liquidity') }}
),

treasury_liquidity_unpivot as (
    select
        month,
        entity_name,
        amount_usd,
        case
            when
                entity_name in (
                    'NOTIONAL_POOL_ACCOUNTS', 'SHORT_TERM_INVESTMENTS', 'MEDIUM_LONG_TERM_INVESTMENTS', 'PSP_ACCOUNTS', 'PENDING_INVOICE_PAYMENTS_USD'
                )
                then amount_usd
            when
                entity_name in ('EXPECTED_GP_PAYOUTS_USD', 'EXPECTED_EOR_PAYOUTS_USD', 'TMS_AP_USD_AMOUNT_OUT', 'DEPOSIT_USD_RUNNING_BAL', 'IC_DEBT')
                then -1 * amount_usd
            else amount_usd
        end as amount_with_sign_usd

    from treasury_liquidity
        unpivot (amount_usd for entity_name in (
            total_cash,
            exotic_currency_accounts,
            notional_pool_accounts,
            short_term_investments,
            medium_long_term_investments,
            local_bank_accounts,
            psp_accounts,
            pending_invoice_payments_usd,
            expected_eor_payouts_usd,
            eor_usd_amount_out,
            contractor_usd_amount_out,
            expected_gp_payouts_usd,
            gp_usd_amount_out,
            tms_taxes_and_exp_usd_amount_out,
            tms_ap_usd_amount_out,
            deposit_in,
            deposit_out,
            deposit_usd_running_bal,
            ic_debt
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
        -- Dates
        month
        -- Timestamps
        -- Semi-structured data

    from treasury_liquidity_unpivot
)

select * from final
