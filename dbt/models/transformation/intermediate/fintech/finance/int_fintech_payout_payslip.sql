-- int_fintech_payout_payslip

{{ config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
) }}

with reconciliation_payslips as (
    select *
    from {{ ref('int_reconciliation_payslips')}}
),

reconciliation_status as (
    select
        case
            when is_tms_reconciled and payslip_id is null then '0. reconciled; payslip not marked as paid'
            when is_tms_reconciled and payslip_id is not null and unpaid_amount_lc < 1 then '1. reconciled; payslip ok; amount ok'
            when is_tms_reconciled and payslip_id is not null and unpaid_amount_lc < 3 then '2. reconciled; payslip ok; amount ok (small diff)'
            when is_tms_reconciled and payslip_id is not null and payslip_net_pay_lc is not null then '3. reconciled; payslip ok; amount not ok'
            when
                is_tms_reconciled and payslip_id is not null and payslip_net_pay_lc is null and payout_request_amount_lc is null
                then '4. reconciled; payslip ok; netpay null; payout request null;'
            when
                is_tms_reconciled and payslip_id is not null and payslip_net_pay_lc is null and payout_request_amount_lc is not null
                then '5. reconciled; payslip ok; netpay null; payout request not null;'
            when
                is_tms_reconciled and reconciliation_deel_platform_id is not null and payslip_net_pay_lc is null
                then '6. reconciled; with deelplatform_id; without join with payslip'
            when is_tms_reconciled and reconciliation_deel_platform_id is null then '7. reconciled; without deelplatform_id'
            when is_tms_reconciled = false or is_tms_reconciled is null then '8. not reconciled'
        end as payslip_reconciliation_status,
        *

    from reconciliation_payslips
),

final as (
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

    from reconciliation_status
)

select *
from final
