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

int_contracts as (
    select *
    from {{ ref('int_contracts')}}
),

reconciliation_status as (
    select
        case
            when rp.reconciliation_deel_platform_id is null and rp.payslip_id is not null then '03.01 Payslip only'
            when rp.is_tms_reconciled and rp.reconciliation_deel_platform_id is null then '04.01 TMS Only | null deel_platform_id'
            when rp.is_tms_reconciled and rp.payslip_id is null then '04.02 TMS Only | payslip_id not paid or does not exist'

            when rp.is_tms_reconciled and rp.payslip_id is not null and abs(rp.unpaid_amount_lc) < 1 then '01.01 Match without issues'
            when rp.is_tms_reconciled and rp.payslip_id is not null and abs(rp.unpaid_amount_lc) < 3 then '01.02 Match without issues | small diff'
            when rp.is_tms_reconciled and rp.payslip_id is not null and rp.payslip_net_pay_lc is not null then '02.01 Match with issues | amount not ok'
            when
                rp.is_tms_reconciled and rp.payslip_id is not null and rp.payslip_net_pay_lc is null and rp.payout_request_amount_lc is null
                then '02.02 Match with issues | netpay null; payout request null;'
            when
                rp.is_tms_reconciled and rp.payslip_id is not null and rp.payslip_net_pay_lc is null and rp.payout_request_amount_lc is not null
                then '02.03 Match with issues | netpay null; payout request not null;'
            when rp.is_tms_reconciled = false or rp.is_tms_reconciled is null then '04.03. TMS Only | Not reconciled'
        end as payslip_reconciliation_status,
        iff(left(payslip_reconciliation_status, 2) = '01', true, false) as is_amount_consistent,
        rp.*,
        c.contract_country

    from reconciliation_payslips as rp
        left join int_contracts as c
            on rp.contract_oid = c.contract_oid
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
        is_amount_consistent,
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
