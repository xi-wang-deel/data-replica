-- int_reconciliation_payslips

{{ config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
) }}

with load_forex as (
    select *
    from {{ ref('int_forex') }}
),

payslip_no_event as (-- to be replaced once we have the net pay in the payslip model
    select
        p.payslip_id,
        p.contract_oid,
        p.contract_id,
        g.payroll_event_external_id,
        gitem.net_pay
    from {{ ref('int_payslip_enriched') }} as p
        left join {{ ref('int_g2n_report_items_flattened') }} as gitem
            on p.contract_id = gitem.contract_id
        left join {{ ref('int_g2n_reports') }} as g
            on
                gitem.g2n_report_id = g.g2n_report_id
                and p.cycle_start_date = g.work_cycle_start
    where
        p.payroll_event_external_id is null
        and p.payroll_package_id is null
        and g.payroll_event_external_id is not null
),

base_payslip as ( -- to be replaced once we have the net pay in the payslip model
    select
        coalesce(p.payroll_event_external_id, pp.payroll_event_external_id, payslip_no_event.payroll_event_external_id) as payroll_event_external_id,

        -- Payslip enriched
        p.contract_oid,
        p.contract_id,
        p.eor_contract_id,
        p.payslip_id,
        p.payslip_created_at,
        p.payslip_published_at,
        p.payslip_published_at::date as payslip_published_date,
        p.cycle_start_date,
        p.cycle_end_date,
        p.payslip_status,
        p.net_pay,
        p.contract_type_main as payslip_type,

        -- g2n reports
        gr.g2n_report_id,
        gr.g2n_currency_code,
        gr.net_salaries as g2n_report_total_salaries,
        gr.pay_date,

        -- int_g2n_items_grouped_by_contracts
        gig.base_salary,
        gig.gross_pay,

        -- payout requests
        fpr.amount as payout_request_amount,
        fpr.last_request_payment_done_at


    from
        {{ ref('int_payslip_enriched') }} as p
        inner join {{ ref('int_contracts') }} as c --remove fake/test contracts
            on p.contract_id = c.contract_id
        left join {{ ref('int_payroll_package_enriched') }} as pp
            on
                p.payroll_package_id = pp.payroll_package_id
                and pp.package_type in ('GPPayslips', 'Payslips')
        left join payslip_no_event
            on p.payslip_id = payslip_no_event.payslip_id
        left join {{ ref('int_g2n_reports') }} as gr
            on
                coalesce(p.payroll_event_external_id, pp.payroll_event_external_id, payslip_no_event.payroll_event_external_id)
                = gr.payroll_event_external_id
                and gr.g2n_deleted_at is null
        left join {{ ref('int_g2n_items_grouped_by_contracts') }} as gig
            on
                gr.g2n_report_id = gig.g2n_report_id
                and p.contract_oid = lower(gig.contract_oid)
        left join {{ ref('int_payout_requests_enriched') }} as fpr
            on
                p.payroll_event_external_id = fpr.payroll_event_id
                and p.contract_oid = fpr.contract_oid
                and fpr.payout_request_deleted_at is null
                and fpr.status = 'PAID'
    where
        fpr.payroll_event_id is not null
),

base_tms as (
    select
        itt.financial_transaction_id,
        itt.reconciliation_id,
        itt.amount,
        itt.usd_amount,
        itt.fee,
        itt.creator_type,
        itt.created_at,
        itt.created_at::date as created_date,
        itt.direction,
        itt.financial_account_id,
        itt.currency,
        itr.is_reconciled as is_tms_reconciled,
        itr.deel_platform_id,
        itr.deel_platform_type
    from {{ ref('int_treasury_transactions') }} as itt
        left join {{ ref('int_treasury_reconciliations') }} as itr
            on itt.reconciliation_id = itr.reconciliation_id
    where
        itr.deel_platform_type = 'Payslip'
        and itr.is_processed = true
),

joined as (
    select
        -- IDs
        p.payslip_id,
        p.contract_oid,
        p.g2n_report_id,
        t.reconciliation_id,
        t.deel_platform_id as reconciliation_deel_platform_id,
        t.financial_transaction_id,
        t.financial_account_id,

        -- Strings
        p.payslip_type,
        t.deel_platform_type as reconciliation_deel_platform_type,
        t.currency as tms_currency,
        p.g2n_currency_code as g2n_currency,
        t.creator_type,
        t.direction,

        -- Numerics
        p.base_salary as payslip_base_salary_lc,
        div0(p.base_salary, fx_g2n.fx_rate)::number(38, 2) as payslip_base_salary_usd,
        p.net_pay as payslip_net_pay_lc,
        div0(p.net_pay, fx_g2n.fx_rate)::number(38, 2) as payslip_net_pay_usd,
        p.payout_request_amount as payout_request_amount_lc,
        div0(p.payout_request_amount, fx_g2n.fx_rate)::number(38, 2) as payout_request_amount_usd,
        t.amount as transaction_amount_lc,
        t.usd_amount as transaction_amount_usd,
        t.fee as transaction_fee_lc,
        div0(t.fee, fx_tms.fx_rate)::number(38, 2) as transaction_fee_usd,
        abs(coalesce(payslip_net_pay_lc, 0) - coalesce(transaction_amount_lc, 0) + coalesce(transaction_fee_lc, 0)) as unpaid_amount_lc,

        -- Booleans
        coalesce(t.is_tms_reconciled, false) as is_tms_reconciled,
        iff(transaction_amount_lc = 0.01, true, false) as is_payroll_test,
        count(*) over (partition by p.payslip_id) > 1 as is_duplicate_payslip,
        sum(iff(is_payroll_test, 1, 0)) over (partition by p.payslip_id) > 0 as is_payslip_with_payroll_test,
        count(distinct t.reconciliation_id) over (partition by p.payslip_id) > 1 as is_payslip_with_many_reconciliation,
        iff(t.reconciliation_id is not null and p.payslip_id is null, true, false) as is_reconciliation_without_payslip,

        -- Dates

        -- Timestamps
        p.payslip_created_at,
        t.created_at as transaction_created_at

        -- Semi-structured data

    from base_payslip as p
        full outer join base_tms as t
            on
                p.payslip_id = t.deel_platform_id
        left join load_forex as fx_tms
            on
                fx_tms.from_currency = 'USD'
                and t.currency = fx_tms.to_currency
                and t.created_date = fx_tms.conversion_date
        left join load_forex as fx_g2n
            on
                fx_g2n.from_currency = 'USD'
                and p.g2n_currency_code = fx_g2n.to_currency
                and p.payslip_published_date = fx_g2n.conversion_date
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['payslip_id', 'g2n_report_id', 'financial_transaction_id']) }}
            as payout_payslip_id,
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
        is_reconciliation_without_payslip,

        -- Dates

        -- Timestamps
        payslip_created_at,
        transaction_created_at

    from joined
)

select * from final
