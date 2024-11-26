--tms_cash_classified

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'financial_transaction_id',
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with base_contracts as (
    select
        contract_id,
        case
            when contract_type in ('eor', 'eor_management_fee', 'eor_one_off_management_fee') then 'eor'
            when contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks', 'shield_msa') then 'ic'
            when contract_type in ('gp_client_agreement') then 'gp'
            else 'others'
        end as contract_type_product
    from {{ ref('stg_deel_public__contract') }}

),

base_deposits as (
    select distinct invoice_id
    from {{ ref('deposit_liabilities') }}
),

base_mobility as ( /* using the same definition as rpt_mobility_invoicing_by_type*/
    select invoice_id
    from {{ ref('fact_eor_revenues') }}
    where mobility_revenue_usd > 300
    group by all
),

child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}

    union all

    select *
    from {{ ref('int_credit_notes') }}
),

parent_invoices as (
    select *
    from {{ ref('int_payment_statements') }}

    union all

    select *
    from {{ ref('int_refund_statements') }}
),

base_invoices as (
    select
        case
            when bd.invoice_id is not null then 'deposit'
            when bm.invoice_id is not null then 'mobility'
            when bc.contract_type_product is not null then bc.contract_type_product
            else 'others'
        end as contract_type_product,
        fi.type,
        fi.invoice_id,
        fi.parent_invoice_id,
        fi.payment_amount_usd,
        fi.amount_usd,
        fi.status,
        pfi.payment_method,
        pfi.paid_at,
        sum(fi.payment_amount_usd) over (partition by fi.parent_invoice_id) as total_payment_amount,
        sum(fi.amount_usd) over (partition by fi.parent_invoice_id) as total_amount,
        div0(fi.payment_amount_usd, total_payment_amount) as proportion_payment, --fixing cases where the payment_amount is 0
        div0(fi.amount_usd, total_amount) as proportion_amount,
        coalesce(proportion_payment, proportion_amount) as proportion

    from child_invoices as fi
        left join base_contracts as bc
            on fi.contract_id = bc.contract_id
        left join base_deposits as bd
            on fi.invoice_id = bd.invoice_id
        left join base_mobility as bm
            on fi.invoice_id = bm.invoice_id
        left join parent_invoices as pfi
            on fi.parent_invoice_id = pfi.invoice_id
    where
        fi.is_parent_invoice = false
        and fi.parent_invoice_id is not null

),

base_invoices_per_product as (
    select
        parent_invoice_id,
        max(paid_at) as invoice_paid_at,
        array_agg(payment_method) within group (order by paid_at desc)[0]::string as invoice_payment_method,
        sum(coalesce(payment_amount_usd, amount_usd)) as sum_payment_amount_usd,
        sum(iff(contract_type_product = 'deposit', proportion, 0)) as inv_deposit_perc,
        sum(iff(contract_type_product = 'mobility', proportion, 0)) as inv_mobility_perc,
        sum(iff(contract_type_product = 'eor', proportion, 0)) as inv_eor_perc,
        sum(iff(contract_type_product = 'ic', proportion, 0)) as inv_ic_perc,
        sum(iff(contract_type_product = 'gp', proportion, 0)) as inv_gp_perc,
        sum(iff(contract_type_product = 'others' or contract_type_product is null, proportion, 0)) as inv_others_perc_paid,
        iff(sum_payment_amount_usd = 0, 1, inv_others_perc_paid) as inv_others_perc
    from base_invoices
    group by all
),

base_rec_per_product as (
    select
        iri.reconciliation_id,
        array_agg(bip.invoice_payment_method) within group (order by bip.invoice_paid_at desc)[0]::string as invoice_payment_method,
        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_deposit_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as deposit_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_mobility_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as mobility_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_eor_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as eor_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_ic_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as ic_perc,
        coalesce(sum(bip.sum_payment_amount_usd * bip.inv_gp_perc) / nullif(sum(bip.sum_payment_amount_usd), 0), 0) as gp_perc,

        -- not coalescing here, because we want to return null if not joined
        sum(bip.sum_payment_amount_usd * bip.inv_others_perc) / nullif(sum(bip.sum_payment_amount_usd), 0) as others_perc_join,
        max(iff(bip.parent_invoice_id is null, 1, 0)) as others_perc_not_join,
        coalesce(others_perc_join, others_perc_not_join) as others_perc

    from {{ ref('int_reconciliation_invoices') }} as iri
        left join base_invoices_per_product as bip
            on iri.invoice_id = bip.parent_invoice_id
    group by all
),

final as (
    select
    -- IDs
        t.financial_transaction_id,
        t.reconciliation_id,
        -- Strings
        t.direction,
        bi.invoice_payment_method,
        t.deel_platform_type,
        t.currency,
        t.provider,
        --incoming
        case
            when t.direction = 'INCOMING' and t.is_reconciled = false or t.reconciliation_id is null then 'not_reconciled_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.type in ('Inter-Account', 'Inter-Company') then 'intercompany_account_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_intercompany_payin then 'intercompany_account_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_investments then 'investments_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_cash_pooling and t.type in ('Interest') then 'cash_pooling_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_paygroup then 'paygroup_in'
            when
                t.direction = 'INCOMING' and t.is_reconciled = true and t.deel_platform_type in ('Invoice', 'InvoicePaymentTransaction')
                then 'invoice_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_payroll_software_serv then 'payroll_software_serv_in'

            /*tags*/
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_gp_payin then 'gp_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_pyg_payin then 'paygroup_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_others_payin then 'others_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_eor_gp_ap_others_payin then 'eor_gp_ap_others_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_reversal_refund_payin then 'reversal_refund_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_investments_payin then 'investments_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_eor_payin then 'eor_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_bank_fee_payin then 'bank_fee_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_mobility_payin then 'mobility_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_ic_payin then 'contractor_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_stock_options_payin then 'stock_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_refund_payin then 'refund_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_ap_payin then 'account_payable_in'
            when
                t.direction = 'INCOMING' and t.is_reconciled = true and t.deel_platform_type not in ('Invoice', 'InvoicePaymentTransaction')
                then t.deel_platform_type
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.deel_platform_type is null then 'null_deel_platform_type_in'

            --outgoing
            when t.direction = 'OUTGOING' and t.is_reconciled = false or t.is_reconciled is null then 'not_reconciled_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.type in ('Inter-Account', 'Inter-Company') then 'intercompany_account_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_intercompany_payout then 'intercompany_account_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_paygroup then 'paygroup_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_investments then 'investments_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_eor_payout then 'eor_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_gp_payout then 'gp_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_bank_fee_payout then 'bank_fee_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_cash_pooling and t.type in ('Interest') then 'cash_pooling_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_taxes_exp then 'taxes_and_exp_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_deel_emp_internal then 'internal_employees_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_payroll_software_serv then 'payroll_software_serv_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.financial_account_id = 4902 then 'mobility_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type in ('Withdrawal') then 'withdrawal_out'
            when
                t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type in ('Payslip') and fp.contract_type_main = 'eor'
                then 'eor_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type in ('Payslip') and fp.contract_type_main = 'gp'
                then 'gp_out'
            /*tags*/
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_gp_payout then 'gp_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_pyg_payout then 'paygroup_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_others_payout then 'others_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_eor_gp_ap_others_payout then 'tms_eor_gp_ap_others_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_investments_payout then 'investments_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_eor_payout then 'eor_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_bank_fee_payout then 'fee_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_mobility_payout then 'mobility_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_ic_payout then 'contractor_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_stock_options_payout then 'stock_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_refund_payout then 'refund_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_ap_payout then 'account_payable_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type is null then 'null_deel_platform_type_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type in ('Payslip') and (fp.contract_type_main not in ('gp', 'eor') or fp.contract_type_main is null) then 'other_out'  -- usually null 0 cases where it's not gp or eor, but adding as redundancy
            when
                t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type not in ('Payslip', 'Withdrawal')
                then t.deel_platform_type
        end as cash_burn_type,

        case
            when t.direction = 'INCOMING' and t.is_reconciled = false or t.reconciliation_id is null then 'transaction__not_reconciled_in'
            when
                t.direction = 'INCOMING' and t.is_reconciled = true and t.type in ('Inter-Account', 'Inter-Company')
                then 'transaction__intercompany_account_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_intercompany_payin then 'tags__intercompany_account_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_investments then 'account__investments_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_cash_pooling and t.type in ('Interest') then 'account__cash_pooling_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_paygroup then 'account__paygroup_in'
            when
                t.direction = 'INCOMING' and t.is_reconciled = true and t.deel_platform_type in ('Invoice', 'InvoicePaymentTransaction')
                then 'transaction__invoice_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_payroll_software_serv then 'account__payroll_software_serv_in'

            /*tags*/
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_gp_payin then 'tags__gp_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_pyg_payin then 'tags__paygroup_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_others_payin then 'tags__others_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_eor_gp_ap_others_payin then 'tags__tms_eor_gp_ap_others_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_reversal_refund_payin then 'tags__reversal_refund_payin'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_investments_payin then 'tags__investments_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_eor_payin then 'tags__tms_eor_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_bank_fee_payin then 'tags__bank_fee_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_mobility_payin then 'tags__mobility_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_ic_payin then 'tags__contractor_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_stock_options_payin then 'tags__stock_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_refund_payin then 'tags__refund_in'
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.is_tms_tags_ap_payin then 'tags__account_payable_in'
            when
                t.direction = 'INCOMING' and t.is_reconciled = true and t.deel_platform_type not in ('Invoice', 'InvoicePaymentTransaction')
                then concat('transaction_in__', t.deel_platform_type)
            when t.direction = 'INCOMING' and t.is_reconciled = true and t.deel_platform_type is null then 'transaction_null_deel_platform_type_in'


            --outgoing

            when t.direction = 'OUTGOING' and t.is_reconciled = false or t.is_reconciled is null then 'transaction__not_reconciled_out'
            when
                t.direction = 'OUTGOING' and t.is_reconciled = true and t.type in ('Inter-Account', 'Inter-Company')
                then 'transaction__intercompany_account_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_intercompany_payout then 'tags__intercompany_account_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_paygroup then 'account__paygroup_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_investments then 'account__investments_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_eor_payout then 'tags__eor_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_gp_payout then 'tags__gp_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_bank_fee_payout then 'tags__bank_fee_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_cash_pooling and t.type in ('Interest') then 'account__cash_pooling_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_taxes_exp then 'account__taxes_and_exp_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_deel_emp_internal then 'account__internal_employees_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_payroll_software_serv then 'account__payroll_software_serv_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.financial_account_id = 4902 then 'account__mobility_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type in ('Withdrawal') then 'transaction__withdrawal_out'
            when
                t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type in ('Payslip') and fp.contract_type_main = 'eor'
                then 'transaction__eor_out'
            when
                t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type in ('Payslip') and fp.contract_type_main = 'gp'
                then 'transaction__gp_out'
            /*tags*/
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_gp_payout then 'tags__gp_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_pyg_payout then 'tags__paygroup_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_others_payout then 'tags__others_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_eor_gp_ap_others_payout then 'tags__tms_eor_gp_ap_others_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_investments_payout then 'tags__investments_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_eor_payout then 'tags__eor_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_bank_fee_payout then 'tags__fee_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_mobility_payout then 'tags__mobility_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_ic_payout then 'tags__contractor_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_stock_options_payout then 'tags__stock_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_refund_payout then 'tags__refund_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.is_tms_tags_ap_payout then 'tags__account_payable_out'
            when t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type is null then 'null_deel_platform_type_out'
            when
                t.direction = 'OUTGOING'
                and t.is_reconciled = true
                and t.deel_platform_type in ('Payslip')
                and (fp.contract_type_main not in ('gp', 'eor') or fp.contract_type_main is null)
                then 'other_out'
            when
                t.direction = 'OUTGOING' and t.is_reconciled = true and t.deel_platform_type not in ('Payslip', 'Withdrawal')
                then concat('transaction_out__', t.deel_platform_type)
        end as cash_burn_sub_type,
        -- Numerics
        --incoming
        case when t.direction = 'INCOMING' then t.usd_amount end as tms_cashin_usd,
        iff(cash_burn_type = 'invoice_in', t.usd_amount * bi.deposit_perc, 0) as deposit_usd_amount_in,
        iff(cash_burn_type = 'invoice_in', t.usd_amount * bi.mobility_perc, 0) as mobility_usd_amount_in,
        iff(cash_burn_type = 'invoice_in', t.usd_amount * bi.eor_perc, 0) as eor_usd_amount_in,
        iff(cash_burn_type = 'invoice_in', t.usd_amount * bi.ic_perc, 0) as contractor_usd_amount_in,
        iff(cash_burn_type = 'invoice_in', t.usd_amount * bi.gp_perc, 0) as gp_usd_amount_in,
        iff(cash_burn_type = 'invoice_in', t.usd_amount * coalesce(bi.others_perc, 1), tms_cashin_usd)
            as others_usd_amount_in,
        --outgoing
        case when t.direction = 'OUTGOING' then t.usd_amount end as tms_cashout_usd,
        iff(cash_burn_type in ('withdrawal_out', 'contractor_out'), t.usd_amount, 0) as ic_usd_amount_out,
        iff(cash_burn_type in ('eor_out'), t.usd_amount, 0) as eor_usd_amount_out,
        iff(cash_burn_type in ('gp_out'), t.usd_amount, 0) as gp_usd_amount_out,
        iff(cash_burn_type in ('mobility_out'), t.usd_amount, 0) as mobility_usd_amount_out,
        case
            when cash_burn_type not in ('withdrawal_out', 'eor_out', 'gp_out', 'mobility_out') then tms_cashout_usd
            else 0
        end as others_usd_amount_out,
        -- Booleans
        -- Dates
        -- Timestamps
        t.created_at
    -- Semi-structured data
    from {{ ref('classified_tms_transactions') }} as t
        left join base_rec_per_product as bi
            on
                t.reconciliation_id = bi.reconciliation_id
                and t.is_reconciled = true
        left join {{ ref('fact_payslips') }} as fp
            on
                t.deel_platform_id = fp.payslip_id
                and t.deel_platform_type = 'Payslip'

)

select * from final
