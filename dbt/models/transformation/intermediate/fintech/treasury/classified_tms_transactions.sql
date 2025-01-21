--classified_tms_transactions.sql

{{
  config(
    materialized = 'table',
    unique_key = 'financial_transaction_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with
base_accounts as (
    select
        financial_account_id,
        name,
        lower(name) like '%investments%' as is_account_investments,
        lower(name) like '%cash pooling%' or financial_account_id in (15, 16, 19) as is_account_cash_pooling,
        lower(name) like '%paygroup%' as is_account_paygroup,
        financial_account_id = 10 as is_account_deposit_refund,
        financial_account_id = 12 as is_account_taxes_exp,
        financial_account_id in (11, 1806, 1035, 1876, 3172, 7082) as is_account_deel_emp_internal,
        account_use = 'Pay Out - Payroll Software Serv' as is_account_payroll_software_serv,
        is_subledger_account
    from {{ ref('int_treasury_account') }}
),


tags_classified as (
    select
        ta.reconciliation_id,
        -- incoming
        max(iff(
            tt.name in
            (
                'Accounts Payable - Payment', 'Accounts Payable', 'Vendor payment', 'Expenses',
                'Corporate Income Tax payment', 'Payment - Supplier', 'Tax payment on portfolio Deposit account',
                'VAT Payment', 'Fines & Penalty'
            ), true, false
        ))
            as is_tms_tags_ap_payin,
        max(iff(
            tt.name in
            (
                'Bank Fee', 'Bank Fees', 'Bank fees', 'Stripe Fee', 'VISA Payment',
                'Salary Bank Fees Refund'
            ), true, false
        ))
            as is_tms_tags_bank_fee_payin,
        max(iff(
            tt.name in
            (
                'EOR Payroll with fees', 'EOR Payroll', 'Social security Payroll payment',
                'Pension Payments', 'Payroll Tax', 'Social benefits payroll', 'EOR local Expenses',
                'Refund  Social Security Reserve', 'EOR payment - Failed', 'Employee overpayment',
                'Payroll Payout', 'FTE payroll', 'EOR payroll deductions', 'Off Cycle Payroll',
                'Personal Income Tax', 'EOR Benefits or Perks', 'Gusto', 'EOR Advances to employees',
                'Welfare refund', 'Payment - Payroll', 'Termination', 'ICP Payment',
                'Employer contribution', 'TAX - Local', 'Tax Social Security', 'Gusto - Tax refund',
                'Stamp duty tax', 'SAT - IVA WITHHOLDING TAX ON PROFESSIONAL FEES',
                'SAT - VAT', 'Local Software', 'EOR Medical Exams',
                'SAT - ISR WITHHOLDING TAX ON SALARIES',
                'Extra amount on top of salary to cover charges'
            ), true, false
        )) as is_tms_tags_eor_payin,
        max(iff(
            tt.name in
            (
                'Client payment',
                'Customer/Client Receipt', 'Client Payment',

                'Stripe Collection', 'Unrecognised Client Payment',
                'Partner payments',

                'Client Payment - Open Account', 'Tax Payment',
                'Tax Federal', 'TAX - Federal', 'Bank Withholding Tax', 'US Tax',

                'CC Payment', 'income sublease', 'Deel fees', 'Client Payment - Open Account',

                'Unknown', 'US Tax', 'Tax Federal', 'Need More Info'
            ), true, false
        ))
            as is_tms_tags_eor_gp_ap_others_payin,
        max(iff(
            tt.name in
            (
                'Failed Payment', 'Failed Payment with difference', 'Returned payment',
                'Client Payment - overpayment', 'Client Payment - With Fee',
                'VAT Refund', 'Overpayment', 'Reimbursement', 'Rejection', 'Payment Failed',
                'Failed payment - with Fees', 'Client Payment - Underpayment',
                'Double payment', 'Returned payment ',
                'Client refund', 'Client Refund', 'Client Advance Repayment',
                'Reimbursement', 'Client Payment - Underpayment'
            ), true, false
        )) as is_tms_reversal_refund_payin,
        max(iff(tt.name in ('Global Payroll Payment', 'Global Payroll Customer Receipt'), true, false)) as is_tms_tags_gp_payin,
        max(iff(
            tt.name in
            (
                'Contractor Advance Repayment', 'Contractor Withdrawal', 'Contractor payment',
                'contractor advance repayment', 'Contractor Payment - Canceled Payment',
                'Chargeback', 'Contractor payment - Overpayment', 'Withdrawal issue'
            ), true, false
        ))
            as is_tms_tags_ic_payin,
        max(iff(
            tt.name in
            (
                'Intra-Company', 'Inter-Company', 'Inter-account transfer', 'Intercompany',
                'Interaccount Transfer', 'Inter-company Bank Transfer', 'Exchange currencies bank account',
                'Funding from INC', 'Withdraw amount from Portfolio', 'Deposit', 'Deel funds NIUM',
                'Funds into Portfolio', 'Affiliate Payment', 'Income funds in bank',
                'Income funds in Bank', 'Topped up balance'
            ), true, false
        ))
            as is_tms_tags_intercompany_payin,
        max(iff(
            tt.name in
            (
                'Interest Income', 'Interest of portfolio', 'Interest Credit', 'Investment Redemption',
                'Investment', 'PROFIT FROM MATURED DEPOSIT', 'Income from investment', 'Interest Debit',
                'Capital Round', 'Equity Administrative Service Agreement', 'Interest Expense'
            ), true, false
        ))
            as is_tms_tags_investments_payin,
        max(iff(tt.name in ('LegalPad Payments'), true, false)) as is_tms_tags_mobility_payin,
        max(iff(
            tt.name in
            (
                'No Document', 'Manually Entered into NS', 'Test', 'Roots Bills Payment',
                'Roots Client Payment', 'Stock Option', 'Bank fees returned',
                'Initial Capital (By-laws)', 'Income - Zeitgold old revenue', 'Ramp refund',
                'Need More Info', 'Unknown', 'Suspected fraud', 'Bank/PSP Fee - Opex'
            ), true, false
        ))
            as is_tms_tags_others_payin,
        max(iff(tt.name in ('purchase of company'), true, false)) as is_tms_tags_payout_ma_payin,
        max(iff(
            tt.name in
            (
                'PYG-Payroll fee (GP fee)', 'PYG-Lodgement Fee', 'PYG-SAAS (TOZ sofware subcription)',
                'PYG-COR Fee (Local Contractor of records)', 'PYG-Implementation fee', 'PYG-Recruitment Fee',
                'PYG-Staffing fee (Local EOR fee)', 'PYG-Treasury Fee'
            ), true, false
        ))
            as is_tms_tags_pyg_payin,
        max(iff(tt.name in ('Refunded', 'Client Refund', 'Client refund'), true, false)) as is_tms_tags_refund_payin,
        max(iff(tt.name in ('Stock Option Payment'), true, false)) as is_tms_tags_stock_options_payin,


        -- outgoing

        max(iff(
            tt.name in
            (
                'Accounts Payable - Payment', 'Accounts Payable', 'Vendor payment',
                'Expenses', 'Corporate Income Tax payment', 'Payment - Supplier',
                'Tax payment on portfolio Deposit account', 'VAT Payment', 'Fines & Penalty',
                'Vendor - Withholding tax', 'SAT - ISR WITHHOLDING TAX ON SALARIES'
            ), true, false
        ))
            as is_tms_tags_ap_payout,
        max(iff(
            tt.name in
            (
                'Bank Fee', 'Bank Fees', 'Bank fees', 'Stripe Fee', 'VISA Payment',
                'Salary Bank Fees Refund'
            ), true, false
        )) as
        is_tms_tags_bank_fee_payout,
        max(iff(
            tt.name in
            (
                'EOR Payroll', 'Social security Payroll payment', 'Payroll Tax', 'EOR local Expenses',
                'EOR payroll deductions', 'Pension Payments', 'Off Cycle Payroll', 'Payment - Payroll',
                'FTE payroll', 'Termination', 'EOR Benefits or Perks', 'EOR Payroll with fees',
                'Tax Social Security', 'Social benefits payroll', 'Personal Income Tax',
                'Payroll Payout', 'TAX - Local', 'Employer contribution', 'ICP Payment',
                'Garnishment', 'EOR Advances to employees', 'EOR Medical Exams',
                'SAT - IVA WITHHOLDING TAX ON PROFESSIONAL FEES',
                'Stamp duty tax', 'Local Software', 'Extra amount on top of salary to cover charges',
                'SAT - VAT', 'Gusto', 'EOR payment - Failed'
            ), true, false
        ))
            as is_tms_tags_eor_payout,
        max(iff(tt.name in ('Global Payroll Payment', 'Global Payroll Customer Receipt'), true, false)) as is_tms_tags_gp,
        max(iff(
            tt.name in
            (
                'Failed Payment', 'Failed Payment with difference', 'Client payment', 'Returned payment',
                'Client Payment', 'Client Payment - overpayment', 'Client Payment - With Fee',
                'Client Payment - Underpayment', 'Tax Payment', 'Tax Federal', 'TAX - Federal',
                'Bank Withholding Tax', 'US Tax', 'Client refund', 'Client Refund', 'Reimbursement',
                'Returned Payment', 'CC Payment', 'Customer/Client Receipt', 'Overpayment',
                'Reimbursement', 'Underpayment', 'Double payment', 'Unknown', 'IRS Payroll payment',
                'Us Tax', 'Client Payment - Open Account', 'Reimbursement', 'Payment Failed', 'Deel fees',
                'income sublease', 'Need More Info', 'Stock Option Payment', 'Local collection'
            ), true, false
        ))
            as is_tms_tags_eor_gp_ap_others_payout,
        max(iff(tt.name in ('Global Payroll Payment', 'Global Payroll Customer Receipt'), true, false)) as is_tms_tags_gp_payout,
        max(iff(
            tt.name in
            (
                'Contractor Withdrawal', 'Contractor payment', 'contractor advance repayment',
                'Contractor Payment - Canceled Payment', 'Chargeback', 'Contractor payment - Overpayment',
                'Withdrawal issue'
            ), true, false
        ))
            as is_tms_tags_ic_payout,
        max(iff(
            tt.name in
            (
                'Intra-Company', 'Inter-Company', 'Inter-account transfer', 'Interaccount Transfer',
                'Inter-company Bank Transfer', 'Exchange currencies bank account', 'Funding from INC', 'Withdraw amount from Portfolio',
                'Deposit', 'Deel funds NIUM', 'Funds into Portfolio', 'Affiliate Payment', 'Income funds in bank',
                'Income funds in Bank', 'Topped up balance'
            ), true, false
        ))
            as is_tms_tags_intercompany_payout,
        max(iff(
            tt.name in
            (
                'Interest Income', 'Interest of portfolio', 'Interest Credit', 'Investment',
                'Investment Redemption', 'Interest Debit', 'Capital Round', 'Interest Expense'
            ), true, false
        ))
            as is_tms_tags_investments_payout,
        max(iff(tt.name in ('LegalPad Payments'), true, false)) as is_tms_tags_mobility_payout,
        max(iff(
            tt.name in
            (
                'Manually Entered into NS', 'No Document', 'Test', 'Unknown', 'Suspected fraud',
                'Bank fees returned', 'Initial Capital (By-laws)', 'Need More Info', 'Income - Zeitgold old revenue',
                'Bank/PSP Fee - Opex'
            ), true, false
        ))
            as is_tms_tags_others_payout,
        max(iff(tt.name in ('purchase of company'), true, false)) as is_tms_tags_payout_ma_payout,
        max(iff(
            tt.name in
            (
                'PYG-COR Fee (Local Contractor of records)', 'PYG-Payroll fee (GP fee)',
                'PYG-Staffing fee (Local EOR fee)', 'PYG-Lodgement Fee', 'PYG-Implementation fee',
                'PYG-Recruitment Fee', 'PYG-Treasury Fee'
            ), true, false
        ))
            as is_tms_tags_pyg_payout,
        max(iff(tt.name in ('Refunded', 'Client Refund', 'Client refund'), true, false)) as is_tms_tags_refund_payout,
        max(iff(tt.name in ('Stock Option Payment'), true, false)) as is_tms_tags_stock_options_payout,
        max(iff(tt.name in ('Failed Payment', 'Failed Payment with difference'), true, false)) as is_tms_tag_failed_payment

    from {{ ref('stg_deel_treasury__reconciliation_transaction_tags') }} as ta
        inner join {{ ref('stg_deel_treasury__tags') }} as tt
            on ta.tag_id = tt.tag_id
    group by 1
),

base_tms as (
    select
        t.financial_transaction_id,
        t.reconciliation_id,
        t.financial_account_id,
        t.amount,
        t.currency,
        t.provider,
        coalesce(t.usd_amount, t.amount / if.fx_rate) as usd_amount,
        r.deel_platform_id,
        r.deel_platform_type,
        r.is_reconciled,
        r.type,
        t.created_at,
        t.direction,
        t.usd_amount is null as is_null_amount_usd,
        ba.name as account_name,
        ba.is_account_investments,
        ba.is_account_cash_pooling,
        ba.is_account_paygroup,
        ba.is_account_payroll_software_serv,
        ba.is_account_deel_emp_internal,
        ba.is_subledger_account,
        ba.is_account_deposit_refund,
        iff(ba.is_account_taxes_exp = true and tags.is_tms_tag_failed_payment = false, true, false) as is_account_taxes_exp,

        --incoming
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_ap_payin = 1, false) as is_tms_tags_ap_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_bank_fee_payin = 1, false) as is_tms_tags_bank_fee_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_eor_payin = 1, false) as is_tms_tags_eor_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_eor_gp_ap_others_payin = 1, false)
            as is_tms_tags_eor_gp_ap_others_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_reversal_refund_payin = 1, false) as is_tms_reversal_refund_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_gp_payin = 1, false) as is_tms_tags_gp_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_ic_payin = 1, false) as is_tms_tags_ic_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_intercompany_payin = 1, false) as is_tms_tags_intercompany_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_investments_payin = 1, false) as is_tms_tags_investments_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_mobility_payin = 1, false) as is_tms_tags_mobility_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_others_payin = 1, false) as is_tms_tags_others_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_payout_ma_payin = 1, false) as is_tms_tags_payout_ma_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_pyg_payin = 1, false) as is_tms_tags_pyg_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_refund_payin = 1, false) as is_tms_tags_refund_payin,
        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_stock_options_payin = 1, false) as is_tms_tags_stock_options_payin,

        -- outgoing
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_ap_payout = 1, false) as is_tms_tags_ap_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_bank_fee_payout = 1, false) as is_tms_tags_bank_fee_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_eor_payout = 1, false) as is_tms_tags_eor_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_gp_payout = 1, false) as is_tms_tags_gp_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_eor_gp_ap_others_payout = 1, false)
            as is_tms_tags_eor_gp_ap_others_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_reversal_refund_payin = 1, false) as is_tms_reversal_refund_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_ic_payout = 1, false) as is_tms_tags_ic_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_intercompany_payout = 1, false) as is_tms_tags_intercompany_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_investments_payout = 1, false) as is_tms_tags_investments_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_mobility_payout = 1, false) as is_tms_tags_mobility_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_others_payout = 1, false) as is_tms_tags_others_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_payout_ma_payout = 1, false) as is_tms_tags_payout_ma_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_pyg_payout = 1, false) as is_tms_tags_pyg_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_refund_payout = 1, false) as is_tms_tags_refund_payout,
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_stock_options_payout = 1, false) as is_tms_tags_stock_options_payout

    from {{ ref('stg_deel_treasury__financial_transactions') }} as t
        left join {{ ref('stg_deel_treasury__reconciliations') }} as r
            on t.reconciliation_id = r.reconciliation_id
        left join base_accounts as ba
            on t.financial_account_id = ba.financial_account_id
        left join tags_classified as tags
            on t.reconciliation_id = tags.reconciliation_id
        left join {{ ref('int_forex') }} as if
            on
                t.currency = if.to_currency
                and if.from_currency = 'USD'
                and date_trunc('day', if.conversion_date) = date_trunc('day', t.created_at)

),

final as (
    select
    -- IDs
        financial_transaction_id,
        financial_account_id,
        reconciliation_id,
        deel_platform_id,
        -- Strings
        currency,
        provider,
        deel_platform_type,
        type,
        direction,
        account_name,
        -- Numerics
        amount,
        usd_amount,
        is_null_amount_usd,
        -- Booleans
        --incoming
        is_tms_tags_ap_payin,
        is_tms_tags_bank_fee_payin,
        is_tms_tags_eor_payin,
        is_tms_tags_eor_gp_ap_others_payin,
        is_tms_reversal_refund_payin,
        is_tms_tags_gp_payin,
        is_tms_tags_ic_payin,
        is_tms_tags_intercompany_payin,
        is_tms_tags_investments_payin,
        is_tms_tags_mobility_payin,
        is_tms_tags_others_payin,
        is_tms_tags_payout_ma_payin,
        is_tms_tags_pyg_payin,
        is_tms_tags_refund_payin,
        is_tms_tags_stock_options_payin,
        --outgoing
        is_tms_tags_ap_payout,
        is_tms_tags_bank_fee_payout,
        is_tms_tags_eor_payout,
        is_tms_tags_gp_payout,
        is_tms_tags_eor_gp_ap_others_payout,
        is_tms_reversal_refund_payout,
        is_tms_tags_ic_payout,
        is_tms_tags_intercompany_payout,
        is_tms_tags_investments_payout,
        is_tms_tags_mobility_payout,
        is_tms_tags_others_payout,
        is_tms_tags_payout_ma_payout,
        is_tms_tags_pyg_payout,
        is_tms_tags_refund_payout,
        is_tms_tags_stock_options_payout,
        is_reconciled,
        is_account_investments,
        is_account_cash_pooling,
        is_account_paygroup,
        is_account_payroll_software_serv,
        is_account_deel_emp_internal,
        is_account_taxes_exp,
        is_account_deposit_refund,
        is_subledger_account,
        -- Dates
        -- Timestamps
        created_at
    -- Semi-structured data
    from base_tms
)

select *
from final
