{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

    select
        eor_contract_id,
        contract_id,
        currency,
        deposit_type,
        was_any_deposit_collected,

        --Accrual deposits
        accrual_deposit_amount_usd,
        accrual_deposit_amount,
        accrual_deposit_amount_money_received,
        accrual_deposit_amount_usd_money_received,
        count_accrual_deposit_installments_paid,
        accrual_deposit_first_invoice_issued_at,
        accrual_deposit_first_invoice_paid_at,

        --Severance deposits
        severance_deposit_amount_usd,
        severance_deposit_amount,
        count_severance_deposit_installments_paid,
        severance_deposit_first_invoice_issued_at,
        severance_deposit_first_invoice_paid_at,

        --Standard deposits
        standard_deposit_amount_usd,
        standard_deposit_amount,
        standard_deposit_amount_usd_money_received,
        standard_deposit_amount_money_received,
        count_standard_deposit_invoices_paid,
        standard_deposit_currency,
        standard_deposit_invoice_issued_at,
        standard_deposit_invoice_paid_at,

        -- Deposit refunds
        deposit_refund_amount_usd,
        deposit_refund_amount,
        count_deposit_refund_invoices_paid,
        deposit_refund_currency,
        deposit_refund_invoice_issued_at,
        deposit_refund_invoice_paid_at,

        -- Expected standard deposits
        expected_standard_deposit_currency,
        expected_standard_deposit_amount_usd,
        expected_standard_deposit_amount,
        expected_standard_deposit_invoice_issued_at,

        -- Shield deposits
        shield_deposit_currency,
        shield_deposit_amount_usd,
        shield_deposit_amount,
        count_shield_deposit_invoices_paid,
        shield_deposit_first_invoice_issued_at,
        shield_deposit_first_invoice_paid_at,

        -- Shield deposit refunds
        shield_deposit_refund_currency,
        shield_deposit_refund_amount_usd,
        shield_deposit_refund_amount,

        -- Net position
        deposit_net_position_amount_usd

    from {{ ref('int_master_eor_deposits') }}
