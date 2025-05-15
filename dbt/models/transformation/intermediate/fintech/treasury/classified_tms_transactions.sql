--classified_tms_transactions.sql

{{
  config(
    materialized = 'table',
    unique_key = 'financial_transaction_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with base_accounts as (
    select
        ta.financial_account_id,
        ta.name,
        lower(ta.name) like '%investments%' as is_account_investments,
        lower(ta.name) like '%cash pooling%' or ta.financial_account_id in (15, 16, 19) as is_account_cash_pooling,
        lower(ta.name) like '%hofy%' as is_account_hofy,
        lower(ta.name) like '%paygroup%' and de.country != 'CN' as is_account_paygroup, /*deel uses the chinese accounts as normal entities, not just as paygroup*/
        ta.financial_account_id = 10 as is_account_deposit_refund,
        ta.financial_account_id = 12 as is_account_taxes_exp,
        ta.financial_account_id = 3768 as is_account_mobility,
        ta.financial_account_id in (4902, 1806, 1035, 1876, 3172, 7082) as is_account_deel_emp_internal,
        ta.account_use = 'Pay Out - Payroll Software Serv' as is_account_payroll_software_serv,
        ta.is_subledger_account,

        /*PYG classification*/
        ta.account_use in ('Pay Out - EOR - PYG') as is_account_paygroup_eor,
        ta.account_use in ('Client Money GP - PYG') as is_account_paygroup_gp,
        ta.account_use in ('Corporate Account - PYG') as is_account_paygroup_corporate,
        de.display_name in ('PayGroup - Integrated Workforce Solutions PTY Ltd', 'PayGroup - IWS Bookkeeping Australia Pty Ltd')
            as is_account_paygroup_iws,
        de.display_name in ('PayGroup - Astute International Pty Ltd') as is_account_paygroup_astute,
        de.display_name in ('PayGroup - Managed Payroll Solutions Pty Ltd') as is_account_paygroup_mps
    from {{ ref('int_treasury_account') }} as ta
        left join {{ ref('stg_deel_treasury__legal_entities') }} as de
            on ta.treasury_legal_entity_id = de.treasury_legal_entity_id
),

int_contractor_withdrawals_fintech_margin as (
    select *
    from {{ ref('int_contractor_withdrawals_fintech_margin') }}
    qualify
        row_number() over (partition by withdrawal_id order by payment_created_at asc) = 1
),

treasury_reconciliation_tags as (
    select
        ta.reconciliation_id,
        trim(tt.name) as name
    from {{ ref('stg_deel_treasury__reconciliation_transaction_tags') }} as ta
        inner join {{ ref('stg_deel_treasury__tags') }} as tt
            on ta.tag_id = tt.tag_id
),

tags_classified as (
    select
        tt.reconciliation_id,
        -- incoming + outgoing
        max(iff(tt.name in ('Returned Payment', 'Failed Payment', 'Failed Payment with difference'), true, false)) as is_tms_tag_failed_payment,
        max(iff(tt.name in ('Refunded', 'Client Refund', 'Client refund'), true, false)) as is_tms_tags_refund,
        max(iff(
            tt.name in
            (
                'Intra-Company', 'Inter-Company', 'Inter-account transfer', 'Intercompany',
                'Interaccount Transfer', 'Exchange currencies bank account',
                'Funding from INC', 'Withdraw amount from Portfolio', 'Deposit', 'Deel funds NIUM',
                'Funds into Portfolio', 'Affiliate Payment', 'Income funds in bank',
                'Income funds in Bank', 'Topped up balance', 'Stripe Collection',
                'Inter-Company Bank Transfer', 'Inter-company Bank Transfer'
            ), true, false
        ))
            as is_tms_tags_intercompany,
        max(iff(
            tt.name in
            (
                'Accounts Payable - Payment', 'Accounts Payable', 'Vendor payment',
                'Expenses', 'Corporate Income Tax payment', 'Payment - Supplier',
                'Tax payment on portfolio Deposit account', 'VAT Payment', 'Fines & Penalty',
                'Vendor - Withholding tax', 'SAT - ISR WITHHOLDING TAX ON SALARIES'
            ), true, false
        ))
            as is_tms_tags_ap,
        max(iff(tt.name in ('Stock Option Payment'), true, false)) as is_tms_tags_stock_options,
        max(iff(
            tt.name in
            (
                'Bank Fee', 'Bank Fees', 'Bank fees', 'Stripe Fee', 'VISA Payment',
                'Salary Bank Fees Refund', 'Deel fees', 'Bank/PSP Fee - Opex'
            ), true, false
        ))
            as is_tms_tags_bank_fee,
        max(iff(
            tt.name in
            (
                'EOR Payroll', 'Payroll Tax', 'EOR local Expenses',
                'EOR local Expenses ',
                'EOR payroll deductions', 'Pension Payments', 'Off Cycle Payroll', 'Payment - Payroll',
                'FTE payroll', 'Termination', 'EOR Benefits or Perks', 'EOR Payroll with fees',
                'Tax Social Security', 'Personal Income Tax',
                'Payroll Payout', 'TAX - Local', 'ICP Payment',
                'Garnishment', 'EOR Advances to employees', 'EOR Medical Exams',
                'SAT - IVA WITHHOLDING TAX ON PROFESSIONAL FEES',
                'Stamp duty tax', 'Local Software', 'Extra amount on top of salary to cover charges',
                'SAT - VAT', 'Gusto', 'EOR payment - Failed', 'Refund  Social Security Reserve',
                'Employee overpayment', 'Salary + 20 EUR', 'CC Payment',
                'Salary + 28 cents (EUR) to cover transferwise fee', 'IRS Payroll payment'
            ), true, false
        ))
            as is_tms_tags_eor,
        max(iff(
            tt.name in
            (
                'Global Payroll Payment', 'Global Payroll Customer Receipt',
                'Local collection', 'Customer/Client Receipt'
            ), true, false
        ))
            as is_tms_tags_gp,
        max(iff(
            tt.name in
            (
                'Contractor Advance Repayment', 'Contractor Withdrawal', 'Contractor payment',
                'contractor advance repayment', 'Contractor Payment - Canceled Payment',
                'Chargeback', 'Contractor payment - Overpayment', 'Withdrawal issue',
                'Contractor', 'Contractor payment - underpayment', 'Withdrawal - With Fee',
                'Shield Inv. payment'
            ), true, false
        ))
            as is_tms_tags_ic,
        max(iff(
            tt.name in
            (
                'Client Payment - overpayment', 'Client Payment - overpayment ', 'Client Payment - With Fee',
                'VAT Refund', 'Overpayment', 'Reimbursement', 'Rejection', 'Payment Failed',
                'Failed payment - with Fees', 'Client Payment - Underpayment',
                'Double payment', 'Returned payment ', 'Returned payment',
                'Client refund', 'Client Refund', 'Client Advance Repayment',
                'Reimbursement', 'Client Payment - Underpayment',
                'Underpayment', 'reimbursement'

            ), true, false
        )) as is_tms_reversal_refund,
        max(iff(
            tt.name in
            (
                'Interest Income', 'Interest of portfolio', 'Interest Credit', 'Investment Redemption',
                'Investment', 'PROFIT FROM MATURED DEPOSIT', 'Income from investment', 'Interest Debit',
                'Capital Round', 'Equity Administrative Service Agreement', 'Interest Expense'
            ), true, false
        ))
            as is_tms_tags_investments,
        max(iff(
            tt.name in
            (
                'PYG-Payroll fee (GP fee)', 'PYG-Lodgement Fee', 'PYG-SAAS (TOZ sofware subcription)',
                'PYG-COR Fee (Local Contractor of records)', 'PYG-Implementation fee', 'PYG-Recruitment Fee',
                'PYG-Staffing fee (Local EOR fee)', 'PYG-Treasury Fee'
            ), true, false
        ))
            as is_tms_tags_pyg,
        max(iff(tt.name in ('LegalPad Payments'), true, false)) as is_tms_tags_mobility,
        max(iff(tt.name in ('purchase of company'), true, false)) as is_tms_tags_payout_ma,
        max(
            iff(
                tt.name in (
                    'Client payment', 'Client Payment',
                    'Client Payment - overpayment',
                    'Client Payment - With Fee',
                    'Client Payment - Underpayment',
                    'Unrecognised Client Payment',
                    'Client Payment - Open Account'
                ),
                true,
                false
            )
        ) as is_tms_tags_funding,
        max(iff(
            tt.name in (
                'US Tax', 'Us Tax', 'Tax Payment', 'SAT -  ISRPM', 'Social benefits payroll',
                'SAT - ISR WITHHOLDING TAX ON PROFESSIONAL FEES', 'Social security Payroll payment',
                'TAX - Social Security', 'TAX - Social Security ', 'Bank Withholding Tax',
                'Employer contribution', 'Tax Federal', 'TAX - Federal', 'Gusto - Tax refund',
                'IMSS - CUOTA OBRERO PATRONAL'
            ),
            true,
            false
        ))
            as is_tms_tags_tax,
        -- incoming
        max(iff(
            tt.name in
            (
                'No Document', 'Manually Entered into NS', 'Test', 'Roots Bills Payment',
                'Roots Client Payment', 'Stock Option', 'Stock Option', 'Bank fees returned',
                'Initial Capital (By-laws)', 'Income - Zeitgold old revenue', 'Ramp refund',
                'Need More Info', 'Unknown', 'Suspected fraud'
            ), true, false
        ))
            as is_tms_tags_others_payin,
        max(iff(tt.name in ('income sublease'), true, false)) as is_tms_tags_income_sublease,
        max(iff(tt.name in ('Capital Round'), true, false)) as is_tms_tags_capital_round,

        -- outgoing
        max(iff(
            tt.name in
            (
                'Manually Entered into NS', 'No Document', 'Test', 'Unknown', 'Suspected fraud',
                'Bank fees returned', 'Initial Capital (By-laws)', 'Need More Info', 'Income - Zeitgold old revenue',
                'Bank/PSP Fee - Opex'
            ), true, false
        ))
            as is_tms_tags_others_payout,
        max(iff(tt.name in ('purchase of company'), true, false)) as is_tms_tags_payout_ma_payout

    from treasury_reconciliation_tags as tt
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
        ba.is_account_hofy,
        ba.is_account_paygroup,
        ba.is_account_mobility,
        ba.is_account_payroll_software_serv,
        ba.is_account_deel_emp_internal,
        ba.is_subledger_account,
        ba.is_account_deposit_refund,
        ba.is_account_paygroup_eor,
        ba.is_account_paygroup_gp,
        ba.is_account_paygroup_corporate,
        ba.is_account_paygroup_iws,
        ba.is_account_paygroup_astute,
        ba.is_account_paygroup_mps,
        iff(ba.is_account_taxes_exp = true and tags.is_tms_tag_failed_payment = false, true, false) as is_account_taxes_exp,
        -- incoming + outgoing
        coalesce(tags.is_tms_tag_failed_payment, false) as is_tms_tag_failed_payment,
        coalesce(tags.is_tms_tags_refund, false) as is_tms_tags_refund,
        coalesce(tags.is_tms_tags_intercompany, false) as is_tms_tags_intercompany,
        coalesce(tags.is_tms_tags_ap, false) as is_tms_tags_ap,
        coalesce(tags.is_tms_tags_stock_options, false) as is_tms_tags_stock_options,
        coalesce(tags.is_tms_tags_bank_fee, false) as is_tms_tags_bank_fee,
        coalesce(tags.is_tms_tags_eor, false) as is_tms_tags_eor,
        coalesce(tags.is_tms_tags_gp, false) as is_tms_tags_gp,
        coalesce(tags.is_tms_tags_ic, false) as is_tms_tags_ic,
        coalesce(tags.is_tms_tags_pyg, false) as is_tms_tags_pyg,
        coalesce(tags.is_tms_reversal_refund, false) as is_tms_reversal_refund,
        coalesce(tags.is_tms_tags_investments, false) as is_tms_tags_investments,
        coalesce(tags.is_tms_tags_mobility, false) as is_tms_tags_mobility,
        coalesce(tags.is_tms_tags_funding, false) as is_tms_tags_funding,
        coalesce(tags.is_tms_tags_payout_ma, false) as is_tms_tags_payout_ma,
        coalesce(tags.is_tms_tags_tax, false) as is_tms_tags_tax,
        coalesce(tags.is_tms_tags_income_sublease, false) as is_tms_tags_income_sublease,
        coalesce(tags.is_tms_tags_capital_round, false) as is_tms_tags_capital_round,
        --incoming

        coalesce(t.direction = 'INCOMING' and tags.is_tms_tags_others_payin = 1, false) as is_tms_tags_others_payin,

        -- outgoing
        coalesce(t.direction = 'OUTGOING' and tags.is_tms_tags_others_payout = 1, false) as is_tms_tags_others_payout,
        coalesce(cw.is_internal_deel_contractor, false) as is_internal_deel_contractor_withdrawal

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
        left join int_contractor_withdrawals_fintech_margin as cw
            on
                r.deel_platform_id = cw.withdrawal_id
                and r.deel_platform_type = 'Withdrawal'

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
        -- incoming + outgoing
        is_tms_tag_failed_payment,
        is_tms_tags_refund,
        is_tms_tags_intercompany,
        is_tms_tags_ap,
        is_tms_tags_stock_options,
        is_tms_tags_bank_fee,
        is_tms_tags_eor,
        is_tms_tags_gp,
        is_tms_tags_ic,
        is_tms_tags_pyg,
        is_tms_reversal_refund,
        is_tms_tags_investments,
        is_tms_tags_mobility,
        is_tms_tags_payout_ma,
        is_tms_tags_funding,
        is_tms_tags_tax,
        is_tms_tags_income_sublease,
        is_tms_tags_capital_round,
        --incoming
        is_tms_tags_others_payin,
        --outgoing
        is_tms_tags_others_payout,
        is_reconciled,
        is_account_investments,
        is_account_cash_pooling,
        is_account_hofy,
        is_account_paygroup,
        is_account_paygroup_eor,
        is_account_paygroup_gp,
        is_account_paygroup_corporate,
        is_account_paygroup_iws,
        is_account_paygroup_astute,
        is_account_paygroup_mps,
        is_account_payroll_software_serv,
        is_account_deel_emp_internal,
        is_account_taxes_exp,
        is_account_mobility,
        is_account_deposit_refund,
        is_subledger_account,
        is_internal_deel_contractor_withdrawal,
        -- Dates
        -- Timestamps
        created_at
    -- Semi-structured data
    from base_tms
)

select *
from final
