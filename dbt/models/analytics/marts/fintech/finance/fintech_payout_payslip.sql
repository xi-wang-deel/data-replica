-- fintech_payout_payslip

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        payout_payslip_id,
        payslip_id,
        contract_oid,
        g2n_report_id,
        reconciliation_id,
        reconciliation_deel_platform_id,
        financial_transaction_id,
        financial_account_id,

        -- Strings
        payslip_type,
        reconciliation_deel_platform_type,
        contract_country,
        tms_currency,
        g2n_currency,
        creator_type,
        direction,
        payslip_reconciliation_status,

        -- Numerics
        payslip_base_salary_lc,
        payslip_base_salary_usd,
        payslip_net_pay_lc,
        payslip_net_pay_usd,
        payout_request_amount_lc,
        payout_request_amount_usd,
        transaction_amount_lc,
        transaction_amount_usd,
        transaction_fee_lc,
        transaction_fee_usd,
        unpaid_amount_lc,

        -- Booleans
        is_tms_reconciled,
        is_payroll_test,
        is_duplicate_payslip,
        is_payslip_with_payroll_test,
        is_payslip_with_many_reconciliation,

        -- Dates

        -- Timestamps
        payslip_created_at,
        transaction_created_at

        -- Semi-structured data

    from {{ ref('int_fintech_payout_payslip') }}
)

select *
from final