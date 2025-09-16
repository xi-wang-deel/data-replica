-- int_treasury_cash_classified

{{ config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
) }}

with base_contracts as (
    select
        contract_id,
        case
            when contract_type in ('eor', 'eor_management_fee', 'eor_one_off_management_fee') then 'eor'
            when contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks', 'shield_msa') then 'ic'
            when contract_type in ('gp_client_agreement') then 'gp'
            when contract_type in ('peo_service_fee', 'peo_csa', 'peo') then 'peo'
            when contract_type in ('prepaid_billing', 'prepaid_funding_statement') then 'prepaid'
            else 'others'
        end as contract_type_product
    from {{ ref('stg_deel_public__contract') }}
),

base_deposits as (
    select distinct invoice_id
    from {{ ref('int_deposits') }}

    union all

    /*int_deposit_liabilities has the internal invoice, this shows the bank (msa) shield invoice */
    select distinct shield_child_invoice_id as invoice_id
    from {{ ref('int_fintech_child_invoices_shield') }}
    where
        total_shield_deposit_lc > 0
),

base_mobility as ( /* using the same definition as rpt_mobility_invoicing_by_type*/
    select invoice_id
    from {{ ref('int_eor_revenues') }}
    where mobility_revenue_usd > 300
    group by all
),

child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

int_payment_statements as (
    select *
    from {{ ref('int_payment_statements') }}
),

int_reconciliation_invoices as (
    select *
    from {{ ref('int_reconciliation_invoices') }}
),

classified_tms_transactions as (
    select
        *,
        case
            when is_account_cash_pooling and lower(account_name) like '%jpm%' then 'jpm'
            when is_account_cash_pooling and lower(account_name) like '%citibank%' then 'citi'
            when is_account_cash_pooling and lower(account_name) like '%wise%' then 'wise'
            else 'others'
        end as cash_pooling_bank
    from {{ ref('classified_tms_transactions') }}
),

int_payslip_enriched as (
    select *
    from {{ ref('int_payslip_enriched') }}
    where payslip_deleted_at is null
),

child_invoices_joined as ( /*get child invoice fields and categorize invoice into deposit/mobility and contract type*/
    select
        case
            when bd.invoice_id is not null then 'deposit'
            when bm.invoice_id is not null then 'mobility'
            else 'invoice'
        end as deposity_mobility_invoice,
        coalesce(bc.contract_type_product, 'others') as contract_type_product,
        fi.type,
        fi.type = 'GP_FUNDING_STATEMENT' as is_gp_funding_statement,
        fi.invoice_id,
        fi.parent_invoice_id,
        fi.payment_amount_usd,
        fi.amount_usd,
        fi.status,
        pfi.payment_method,
        pfi.paid_at,
        sum(fi.payment_amount_usd) over (partition by fi.parent_invoice_id) as total_payment_amount,
        sum(fi.amount_usd) over (partition by fi.parent_invoice_id) as total_amount,
        div0(fi.payment_amount_usd, total_payment_amount) as proportion_payment, /* fixing cases where the payment_amount is 0*/
        div0(fi.amount_usd, total_amount) as proportion_amount,
        coalesce(proportion_payment, proportion_amount) as proportion

    from child_invoices as fi
        left join base_contracts as bc
            on fi.contract_id = bc.contract_id
        left join base_deposits as bd
            on fi.invoice_id = bd.invoice_id
        left join base_mobility as bm
            on fi.invoice_id = bm.invoice_id
        left join int_payment_statements as pfi
            on fi.parent_invoice_id = pfi.invoice_id
    where
        fi.parent_invoice_id is not null
),

child_invoices_per_product as ( /* distribute the # of the invoice to each category: deposit, invoice and mobility */
    select
        parent_invoice_id,
        max(paid_at) as invoice_paid_at,
        array_agg(payment_method) within group (order by paid_at desc)[0]::string as invoice_payment_method,
        sum(coalesce(payment_amount_usd, amount_usd)) as sum_payment_amount_usd,
        sum(iff(deposity_mobility_invoice = 'deposit' and contract_type_product = 'eor', proportion, 0)) as deposit_eor_perc,
        sum(iff(deposity_mobility_invoice = 'deposit' and contract_type_product = 'ic', proportion, 0)) as deposit_ic_perc,
        sum(iff(deposity_mobility_invoice = 'deposit' and contract_type_product = 'gp', proportion, 0)) as deposit_gp_perc,
        sum(iff(deposity_mobility_invoice = 'deposit' and (contract_type_product = 'others' or contract_type_product is null), proportion, 0))
            as deposit_others_perc,

        sum(iff(deposity_mobility_invoice = 'mobility', proportion, 0)) as inv_mobility_perc,
        sum(iff(deposity_mobility_invoice = 'invoice' and contract_type_product = 'eor', proportion, 0)) as inv_eor_perc,
        sum(iff(deposity_mobility_invoice = 'invoice' and contract_type_product = 'ic', proportion, 0)) as inv_ic_perc,
        sum(iff(deposity_mobility_invoice = 'invoice' and contract_type_product = 'gp' and not (is_gp_funding_statement), proportion, 0))
            as inv_gp_perc,
        sum(iff(deposity_mobility_invoice = 'invoice' and contract_type_product = 'gp' and is_gp_funding_statement, proportion, 0))
            as inv_gp_funding_perc,

        sum(iff(deposity_mobility_invoice = 'invoice' and contract_type_product = 'peo', proportion, 0)) as inv_peo_perc,
        sum(iff(deposity_mobility_invoice = 'invoice' and contract_type_product = 'prepaid', proportion, 0)) as inv_prepaid_perc,
        sum(iff(deposity_mobility_invoice = 'invoice' and contract_type_product = 'others' or contract_type_product is null, proportion, 0))
            as inv_others_perc_paid,
        iff(sum_payment_amount_usd = 0, 1, inv_others_perc_paid) as inv_others_perc
    from child_invoices_joined
    group by all
),

base_rec_per_product as ( /* calulate % of the invoice to each category deposit, invoice and mobility */
    select
        iri.reconciliation_id,
        array_agg(bip.invoice_payment_method) within group (order by bip.invoice_paid_at desc)[0]::string as invoice_payment_method,
        coalesce(sum(bip.sum_payment_amount_usd * bip.deposit_eor_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as deposit_eor_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.deposit_ic_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as deposit_ic_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.deposit_gp_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as deposit_gp_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.deposit_others_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as deposit_others_perc,

        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_mobility_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as mobility_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_eor_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as eor_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_ic_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as ic_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_gp_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as gp_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_gp_funding_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as gp_funding_perc,

        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_peo_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as peo_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_prepaid_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as prepaid_perc,

        /* not coalescing here, because it should return null if not joined */
        sum(bip.sum_payment_amount_usd * bip.inv_others_perc) / nullif(sum(bip.sum_payment_amount_usd), 0) as others_perc_join,
        max(iff(bip.parent_invoice_id is null, 1, 0)) as others_perc_not_join,
        coalesce(others_perc_join, others_perc_not_join) as others_perc

    from int_reconciliation_invoices as iri
        left join child_invoices_per_product as bip
            on iri.invoice_id = bip.parent_invoice_id
    group by all
),

base_rec_per_product_unpivoted as ( /* unpivot the numeric columns to keep just one amount field */
    select
        reconciliation_id,
        invoice_payment_method,
        lower(invoice_type) as invoice_type,
        case
            when lower(invoice_type) like '%gp_%' then 'gp'
            when lower(invoice_type) like '%ic_%' then 'ic'
            when lower(invoice_type) like '%eor_%' then 'eor'
            when lower(invoice_type) like '%peo_%' then 'peo'
            when lower(invoice_type) like '%prepaid_%' then 'prepaid'
            when lower(invoice_type) like '%others_%' then 'others'
            when lower(invoice_type) like '%mobility_%' then 'mobility'
        end as invoice_contract_type,
        value
    from base_rec_per_product
        unpivot (
            value for invoice_type in (
                deposit_eor_perc,
                deposit_ic_perc,
                deposit_gp_perc,
                deposit_others_perc,
                mobility_perc,
                eor_perc,
                ic_perc,
                gp_perc,
                gp_funding_perc,
                peo_perc,
                prepaid_perc,
                others_perc
            )
        )
    where
        value > 0 /* exclude lines without any amount*/
),

classified_tms_transactions_joined as ( /* create new fields to classify all financial transactions */
    select
        t.financial_transaction_id,
        t.reconciliation_id,
        t.financial_account_id,

        t.direction,
        bi.invoice_payment_method,
        case
            when t.deel_platform_type = 'InvoicePaymentTransaction' then 'Invoice'
            else t.deel_platform_type
        end as deel_platform_type,
        t.currency,
        t.provider,
        bi.invoice_type,
        /*FORMAT: cash_category_ method | L1 | L2 | L3 | contract_type*/
        /*The code has a prioritization rule: intercompany > financial_account_id > deel_platform_type > reconciliation tags
        */
        case
            when t.type in ('Inter-Account', 'Inter-Company') then 'deel_platform_type | intercompany | intercompany | intercompany | not_aplicable'
            when t.is_tms_tags_intercompany then 'reconciliation_tags | intercompany | intercompany | intercompany | not_aplicable'
            when t.is_account_investments then 'financial_account | financial | investment | investment | not_aplicable'
            when
                t.is_account_cash_pooling and t.type in ('Interest')
                then concat('financial_account | financial | cash_pooling | cash_pooling_', t.cash_pooling_bank, ' | not_aplicable')

            when t.is_account_paygroup and t.is_account_paygroup_iws then 'financial_account | paygroup | paygroup | paygroup_iws | not_aplicable'
            when
                t.is_account_paygroup and t.is_account_paygroup_astute
                then 'financial_account | paygroup | paygroup | paygroup_astute | not_aplicable'
            when t.is_account_paygroup and t.is_account_paygroup_mps then 'financial_account | paygroup | paygroup | paygroup_mps | not_aplicable'
            when t.is_account_paygroup and t.is_account_paygroup_eor then 'financial_account | paygroup | paygroup | paygroup_eor | not_aplicable'
            when t.is_account_paygroup and t.is_account_paygroup_gp then 'financial_account | paygroup | paygroup | paygroup_gp | not_aplicable'
            when
                t.is_account_paygroup and t.is_account_paygroup_corporate
                then 'financial_account | paygroup | paygroup | paygroup_corporate | not_aplicable'
            when t.is_account_paygroup then 'financial_account | paygroup | paygroup | paygroup | not_aplicable'
            when t.is_account_hofy then 'financial_account | hofy | hofy | hofy | not_aplicable'

            when t.is_subledger_account then 'financial_account | subledger | subledger | subledger | not_aplicable'
            when
                t.is_account_payroll_software_serv
                then 'financial_account | others | payroll_software_service | payroll_software_service | not_aplicable'
            when t.is_account_taxes_exp then 'financial_account | financial | taxes_and_exp | taxes_and_exp | not_aplicable'
            when t.is_account_deel_emp_internal then 'financial_account | others | internal_employees | internal_employees | not_aplicable'
            when t.is_account_mobility then 'financial_account | others | mobility | mobility | not_aplicable'
            when t.is_account_deposit_refund and t.direction = 'OUTGOING' then 'financial_account | refund | deposit_refund | deposit_refund | others'
            when
                t.deel_platform_type in ('Invoice', 'InvoicePaymentTransaction') and bi.invoice_type like '%deposit%'
                then concat('deel_platform_type | funding | deposit | deposit_', bi.invoice_contract_type, ' | ', bi.invoice_contract_type)
            when
                t.deel_platform_type in ('Invoice', 'InvoicePaymentTransaction') and bi.invoice_type like '%funding%'
                then concat('deel_platform_type | funding | invoice | invoice_funding_', bi.invoice_contract_type, ' | ', bi.invoice_contract_type)

            when
                t.deel_platform_type in ('Invoice', 'InvoicePaymentTransaction')
                then concat('deel_platform_type | funding | invoice | invoice_', bi.invoice_contract_type, ' | ', bi.invoice_contract_type)

            when
                t.deel_platform_type in ('Withdrawal') and t.is_internal_deel_contractor_withdrawal
                then 'deel_platform_type | withdrawal | withdrawal | withdrawal_deel_internal | ic'
            when t.deel_platform_type in ('Withdrawal') then 'deel_platform_type | withdrawal | withdrawal | withdrawal | ic'
            when
                t.deel_platform_type in ('Payslip') and fp.contract_type_main = 'eor'
                then 'deel_platform_type | withdrawal | payslip | payslip_eor | eor'
            when
                t.deel_platform_type in ('Payslip') and fp.contract_type_main = 'gp'
                then 'deel_platform_type | withdrawal | payslip | payslip_gp | gp'
            when t.deel_platform_type in ('Payslip') and t.is_tms_tags_eor then 'deel_platform_type | withdrawal | payslip | payslip_eor | eor'
            when t.deel_platform_type in ('Payslip') and t.is_tms_tags_gp then 'deel_platform_type | withdrawal | payslip | payslip_gp | gp'
            when t.deel_platform_type in ('Payslip') then 'deel_platform_type | withdrawal | payslip | payslip | others'


            /*tags*/
            when t.is_tms_tags_funding then 'reconciliation_tags | funding | client_payment | client_payment | others'
            when t.direction = 'OUTGOING' and t.is_tms_tag_failed_payment then 'reconciliation_tags | refund | refund | refund | others'
            when t.direction = 'INCOMING' and t.is_tms_tag_failed_payment then 'reconciliation_tags | refund | refund | refund | others'

            when t.is_tms_tags_ic then 'reconciliation_tags | others | others | others_ic | ic'
            when t.is_tms_tags_eor then 'reconciliation_tags | others | others | others_eor | eor'
            when t.is_tms_tags_gp then 'reconciliation_tags | others | others | others_gp | gp'
            when t.is_tms_tags_pyg then 'reconciliation_tags | paygroup | paygroup | paygroup | not_aplicable'
            when t.is_tms_reversal_refund then 'reconciliation_tags | refund | refund | refund | others'
            when
                t.is_tms_tags_investments then 'reconciliation_tags | financial | investments | mergers_and_acquisitions | not_aplicable'
            when t.is_tms_tags_bank_fee then 'reconciliation_tags | financial | bank_fee | bank_fee | not_aplicable'
            when t.is_tms_tags_mobility then 'reconciliation_tags | others | others | mobility | others'
            when t.is_tms_tags_tax then 'reconciliation_tags | financial | taxes_and_exp | tax | others'

            when t.is_tms_tags_stock_options then 'reconciliation_tags | financial | stock | stock | not_aplicable'
            when t.is_tms_tags_refund then 'reconciliation_tags | refund | refund | refund | others'
            when t.is_tms_tags_ap then 'reconciliation_tags | financial | account_payable | account_payable | not_aplicable'
            when t.is_tms_tags_income_sublease then 'reconciliation_tags | others | others | income_sublease | not_aplicable'
            when t.is_tms_tags_capital_round then 'reconciliation_tags | others | others | capital_round | not_aplicable'
            when t.is_tms_tags_others_payin or t.is_tms_tags_others_payout then 'reconciliation_tags | others | others | others | others'

            /*payslips not eor and gp*/
            when t.deel_platform_type in ('Payslip') and (fp.contract_type_main not in ('gp', 'eor') or fp.contract_type_main is null)
                then concat('deel_platform_type | others | others | others_', replace(lower(t.deel_platform_type), ' ', '_'), ' | others') -- usually null 0 cases where it's not gp or eor, but adding as redundancy

            /*not defined deel platform type*/
            when
                t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type not in ('Payslip', 'Withdrawal')
                then concat('deel_platform_type | others | others | others_', replace(lower(t.deel_platform_type), ' ', '_'), ' | others')
            when
                t.deel_platform_type not in ('Invoice', 'InvoicePaymentTransaction')
                then concat('deel_platform_type | others | others | others_', replace(lower(t.deel_platform_type), ' ', '_'), ' | others')


            /*reconciled without deel platform type*/
            when t.is_reconciled = true and t.deel_platform_type is null then 'deel_platform_type | others | others| null_deel_platform_type | others'

            /*not reconciled*/
            when
                coalesce(t.is_reconciled, false) = false or t.reconciliation_id is null
                then 'deel_platform_type | not_reconciled | not_reconciled | not_reconciled | not_aplicable'
        end as full_cash_category,

        trim(split_part(full_cash_category, '|', 2)) as cash_category_l1,
        trim(split_part(full_cash_category, '|', 3)) as cash_category_l2,
        trim(split_part(full_cash_category, '|', 4)) as cash_category_l3,
        trim(split_part(full_cash_category, '|', 1)) as cash_category_method,
        trim(split_part(full_cash_category, '|', 5)) as contract_type,
        coalesce(bi.value, 1) * t.usd_amount as amount_usd,
        t.created_at
    from classified_tms_transactions as t
        left join base_rec_per_product_unpivoted as bi
            on
                t.reconciliation_id = bi.reconciliation_id
                and t.is_reconciled = true
        left join int_payslip_enriched as fp
            on
                t.deel_platform_id = fp.payslip_id
                and t.deel_platform_type = 'Payslip'

),

fx_forecast_allocation as (
    select
        *,
        case
            when direction = 'INCOMING' then
                case
                    -- Funding
                    when cash_category_l1 = 'funding' and cash_category_l2 = 'invoice' and cash_category_l3 = 'invoice_ic' then 'ic_payin'
                    when cash_category_l1 = 'funding' and cash_category_l2 = 'invoice' and cash_category_l3 = 'invoice_eor' then 'eor_payin'
                    when cash_category_l1 = 'funding' and cash_category_l2 = 'invoice' and cash_category_l3 in ('invoice_gp', 'invoice_funding_gp') then 'gp_payin'
                    when cash_category_l1 = 'funding' and cash_category_l2 = 'invoice' and cash_category_l3 = 'invoice_peo' then 'gp_payin'
                    when cash_category_l1 = 'funding' and cash_category_l2 = 'invoice' and cash_category_l3 = 'invoice_mobility' then 'forecast_out_of_scope'
                    when cash_category_l1 = 'funding' and cash_category_l2 = 'deposit' and cash_category_l3 = 'deposit_eor' then 'eor_payin'
                    when cash_category_l1 = 'funding' then 'funding_others'

                    -- Others
                    when cash_category_l1 = 'others' and cash_category_l2 = 'others' and cash_category_l3 = 'others_ic' then 'ic_payin'
                    when cash_category_l1 = 'others' and cash_category_l2 = 'others' and cash_category_l3 = 'others_eor' then 'eor_payin'
                    when cash_category_l1 = 'others' and cash_category_l2 = 'others' and cash_category_l3 = 'others_gp' then 'gp_payin'
                    when cash_category_l1 = 'others' and cash_category_l2 = 'others' and cash_category_l3 = 'others_peo' then 'gp_payin'
                    when cash_category_l1 = 'others' and cash_category_l2 = 'payroll_software_service' and cash_category_l3 = 'payroll_software_service' then 'forecast_out_of_scope'

                    -- Financial
                    when cash_category_l1 = 'financial' and cash_category_l2 = 'account_payable' and cash_category_l3 = 'account_payable' then 'forecast_out_of_scope'
                    when cash_category_l1 = 'financial' then 'financial_others'

                    -- Refund
                    when cash_category_l1 = 'refund' then 'forecast_out_of_scope'
                    when cash_category_l1 = 'withdrawal' and cash_category_l2 = 'withdrawal' and cash_category_l3 = 'withdrawal' then 'forecast_out_of_scope'
                    when cash_category_l1 = 'financial' and cash_category_l2 = 'account_payable' and cash_category_l3 = 'account_payable' then 'forecast_out_of_scope'

                    when cash_category_l1 = 'paygroup' then 'forecast_out_of_scope'
                    when cash_category_l1 = 'hofy' then 'forecast_out_of_scope'
                    when cash_category_l1 = 'subledger' then 'forecast_out_of_scope'
                    when cash_category_l1 = 'not_reconciled' and cash_category_l2 = 'not_reconciled' and cash_category_l3 = 'not_reconciled' then 'forecast_out_of_scope'
                    else 'forecast_out_of_scope'
                end
            when direction = 'OUTGOING' then
                case
                    -- Withdrawals
                    when cash_category_l1 = 'withdrawal' and cash_category_l2 = 'withdrawal' and cash_category_l3 = 'withdrawal' then 'ic_payout'
                    when cash_category_l1 = 'withdrawal' and cash_category_l2 = 'payslip' and cash_category_l3 = 'payslip_eor' then 'eor_payout'
                    when cash_category_l1 = 'withdrawal' and cash_category_l2 = 'payslip' and cash_category_l3 = 'payslip_gp' then 'gp_payout'
                    when cash_category_l1 = 'withdrawal' and cash_category_l2 = 'payslip' and cash_category_l3 = 'payslip' then 'gp_payout'
                    when cash_category_l1 = 'withdrawal' and cash_category_l2 = 'withdrawal' and cash_category_l3 = 'withdrawal_deel_internal' then 'ic_payout'

                    -- Others
                    when cash_category_l1 = 'others' and cash_category_l2 = 'others' and cash_category_l3 = 'others_eor' then 'eor_payout'
                    when cash_category_l1 = 'others' and cash_category_l2 = 'others' and cash_category_l3 = 'others_gp' then 'gp_payout'
                    when cash_category_l1 = 'others' and cash_category_l2 = 'others' and cash_category_l3 = 'others_liabilityreportitem' then 'liability'
                    when cash_category_l1 = 'others' and cash_category_l2 = 'internal_employees' and cash_category_l3 = 'internal_employees' then 'eor_payout'

                    -- Refund
                    when cash_category_l1 = 'refund' and cash_category_l2 = 'deposit_refund' and cash_category_l3 = 'deposit_refund' then 'deposit_refund'
                    when cash_category_l1 = 'refund' then 'forecast_out_of_scope'

                    -- Financial
                    when cash_category_l1 = 'financial' and cash_category_l2 = 'account_payable' and cash_category_l3 = 'account_payable' then 'account_payable'
                    when cash_category_l1 = 'financial' then 'financial_others'

                    when cash_category_l1 = 'paygroup' then 'forecast_out_of_scope'
                    when cash_category_l1 = 'hofy' then 'forecast_out_of_scope'
                    when cash_category_l1 = 'subledger' then 'forecast_out_of_scope'
                    when cash_category_l1 = 'funding' then 'funding_others'
                    when cash_category_l1 = 'not_reconciled' and cash_category_l2 = 'not_reconciled' and cash_category_l3 = 'not_reconciled' then 'forecast_out_of_scope'
                    else 'forecast_out_of_scope'
                end
        end as fx_forecast_allocation

    from classified_tms_transactions_joined
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['financial_transaction_id', 'invoice_type', 'contract_type']) }} as unique_key,
        financial_transaction_id,
        reconciliation_id,
        financial_account_id,
        -- Strings
        direction,
        invoice_payment_method,
        deel_platform_type,
        currency,
        provider,
        invoice_type,
        full_cash_category,
        cash_category_l1,
        cash_category_l2,
        cash_category_l3,
        cash_category_method,
        contract_type,
        fx_forecast_allocation,
        -- Numerics
        amount_usd,
        -- Booleans
        -- Dates
        -- Timestamps
        created_at
        -- Semi-structured data

    from fx_forecast_allocation
)

select * from final
