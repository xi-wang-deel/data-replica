-- fintech_payout_payslip

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}

with final as (
    select
        unique_key,
        request_id,
        legal_entity_id,
        payroll_event_id,
        beneficiary_profile_id,
        payout_package_id,
        payslip_id,
        contract_id,
        contract_oid,
        financial_account_id,
        deel_platform_id,
        payroll_event_external_id,

        -- Strings
        debtor_provider,
        payslip_publishing_status,
        beneficiary_name,
        purpose_code,
        product,
        status,
        employment_country,
        currency,
        payout_type,
        payer,
        payslip_status,
        tms_currency,
        match_case_description,

        -- Numerics
        payout_package_amount,
        payout_package_amount_usd,
        payslip_net_pay_lc,
        payslip_net_pay_usd,
        tms_amount,
        tms_amount_usd,
        tms_fee,
        tms_fee_usd,
        unpaid_amount_lc,
        unpaid_amount_usd,
        package_unpaid_amount_lc,
        package_unpaid_amount_usd,
        count_tms_transactions,
        count_tms_reconciliations,
        days_cycle_end_tms_transaction,

        -- Booleans
        is_amount_consistent,
        has_platform_tms_join,
        is_dry_run,
        is_tms_reconciled,
        is_payroll_test,
        is_duplicate_payslip,
        is_payslip_with_payroll_test,
        is_external_debtor_provider,
        has_tms_valid_payslip_id,
        has_multiple_payslips_same_cycle,
        is_payslip_amount_consistent,
        is_package_amount_consistent,

        -- Dates
        -- Timestamps
        payslip_published_at,
        tms_transaction_created_date,
        payroll_cycle_start,
        payroll_cycle_end,

        -- Semi-structured data
        tms_amount_array,
        financial_transaction_id_array,
        reconciliation_id_array,
        possible_payslip_id_array,
        possible_reconciliation_id_array,
        payslip_id_same_cycle_array

    from {{ ref('int_fintech_payout_payslip') }}
)

select *
from final
