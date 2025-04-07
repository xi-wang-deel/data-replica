--fintech_payout_payslip

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}

with payslip_no_event as (-- to be replaced once we have the net pay in the payslip model
    select
        p.payslip_id,
        p.contract_oid,
        p.contract_id,
        g.payroll_event_external_id,
        gitem.net_pay
    from {{ ref('fact_payslips') }} as p
        left join {{ ref('gross_to_net_payroll_report_items') }} as gitem
            on p.contract_id = gitem.contract_id
        left join {{ ref('gross_to_net_payroll_reports') }} as g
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
        p.contract_oid,
        p.contract_id,
        p.eor_contract_id,
        p.payslip_id,
        p.payslip_created_at,
        coalesce(p.payroll_event_external_id, pp.payroll_event_external_id, payslip_no_event.payroll_event_external_id) as payroll_event_external_id,
        p.cycle_start_date,
        p.cycle_end_date,
        gr.g2n_report_id,
        gri.g2n_report_item_id,
        gri.base_salary,
        gri.gross_pay,
        p.payslip_status,
        p.net_pay,
        p.contract_type_main as payslip_type,
        gr.net_salaries as g2n_report_total_salaries
    from
        {{ ref('fact_payslips') }} as p
        inner join {{ ref('dim_contracts') }} as c --remove fake/test contracts
            on p.contract_id = c.contract_id
        left join {{ ref('payroll_packages') }} as pp
            on
                p.payroll_package_id = pp.payroll_package_id
                and pp.package_type in ('GPPayslips', 'Payslips')
        left join payslip_no_event
            on p.payslip_id = payslip_no_event.payslip_id
        left join {{ ref('gross_to_net_payroll_reports') }} as gr
            on
                coalesce(p.payroll_event_external_id, pp.payroll_event_external_id, payslip_no_event.payroll_event_external_id)
                = gr.payroll_event_external_id
        left join {{ ref('gross_to_net_payroll_report_items') }} as gri
            on
                gr.g2n_report_id = gri.g2n_report_id
                and p.contract_oid = lower(gri.contract_oid)
    where
        gr.g2n_deleted_at is null
        and p.payslip_status = 'published'
    group by all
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
        itt.direction,
        itt.financial_account_id,
        itt.currency,
        itr.is_reconciled,
        itr.deel_platform_id,
        itr.deel_platform_type
    from {{ ref('int_treasury_transactions') }} as itt
        left join {{ ref('int_treasury_reconciliations') }} as itr
            on itt.reconciliation_id = itr.reconciliation_id
    where
        itr.is_processed = true
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['p.payslip_id','p.g2n_report_item_id','p.g2n_report_id', 't.financial_transaction_id']) }}
            as payout_payslip_id,
        p.payslip_id,
        p.contract_oid,
        p.g2n_report_id,
        p.g2n_report_item_id,
        t.reconciliation_id,
        t.financial_transaction_id,
        t.financial_account_id,

        -- Strings
        p.payslip_type,
        t.currency,
        t.creator_type,
        t.direction,
        case
            when t.is_reconciled and p.payslip_id is not null and abs(p.net_pay - t.amount + t.fee) < 1 then '1. reconciled; payslip ok; amount ok'
            when
                t.is_reconciled and p.payslip_id is not null and abs(p.net_pay - t.amount + t.fee) < 3
                then '2. reconciled; payslip ok; amount ok (small diff)'
            when t.is_reconciled and p.payslip_id is not null and p.net_pay is not null then '3. reconciled; payslip ok; amount not ok'
            when t.is_reconciled and p.payslip_id is not null and p.net_pay is null then '4. reconciled; payslip ok; netpay null'
            when
                t.is_reconciled and t.deel_platform_id is not null and p.net_pay is null
                then '5. reconciled; with deelplatform_id; without join with payslip'
            when t.is_reconciled and t.deel_platform_id is null then '6. reconciled; without deelplatform_id'
            when t.is_reconciled = false or t.is_reconciled is null then '7. not reconciled'
        end as payslip_tms_type,

        -- Numerics
        p.base_salary,
        p.net_pay,
        t.amount,
        t.fee,

        -- Booleans
        t.is_reconciled,
        t.usd_amount,
        count(*) over (partition by p.payslip_id) > 1 as is_duplicate_payslip,

        -- Dates
        -- Timestamps
        p.payslip_created_at,
        t.created_at as tms_created_at

        -- Semi-structured data

    from base_payslip as p
        left join {{ ref('dim_contracts') }} as c
            on p.contract_oid = c.contract_oid
        left join base_tms as t
            on
                p.payslip_id = t.deel_platform_id
                and t.deel_platform_type = 'Payslip'
)

select *
from final
