-- rpt_reconciliation_eor_chile.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with date_spine as (
    select distinct first_day_of_month from {{ ref('dim_date') }}
),

off_cycles as (
    select
        invoice_id,
        contract_id,
        due::date as due_date,
        payroll_event_external_id
    from {{ ref('fact_eor_off_cycles') }}
),

hourly_report as (
    select
        invoice_id,
        type,
        sum(total) as total
    from {{ ref('fact_hourly_report') }}
    where
        deleted_at is null
        /* getting only the invoice components from payroll cycle to match with payroll document (g2n) */
        and type not in (
            'anytime_payroll_fee',
            'deposit',
            'local_collection_fee'
        )
    group by all
),

deduction_hourly_report as (
    select
        invoice_id,
        sum(total) as total
    from {{ ref('fact_hourly_report') }}
    where
        deleted_at is null
        /* identifying the fees and non-payroll components in invoice to deduct from the invoice amount,
            allowing to compare the invoice payroll components with payroll components in G2N
        */
        and type in (
            'anytime_payroll_fee',
            'deposit',
            'local_collection_fee'
        )
    group by all
),

fact_invoices as (
    select * from {{ ref('fact_invoices') }}
),

invoice_components as (
    select
        /* getting the invoice components amount per invoice */
        i.invoice_id,
        hr.total as invoice_component_amount,
        hr.type as invoice_component_type
    from fact_invoices as i
        left join hourly_report as hr
            on i.invoice_id = hr.invoice_id --to get the invoice components
    union all
    select
        /* creating one row for the invoice total amount to compare with G2N total amount */
        i.invoice_id,
        i.amount - coalesce(dhr.total, 0) as invoice_component_amount,
        'total' as invoice_component_type
    from fact_invoices as i
        left join deduction_hourly_report as dhr
            on i.invoice_id = dhr.invoice_id -- to deduct fees and non payrolls components from invoice amount
),

invoice_components_joined as (
    select
        /* getting invoice level dimension and off cycle payroll fields to join later with G2N ctes */
        ic.invoice_id,
        fact_invoices.invoice_oid,
        fact_invoices.contract_id,
        fact_invoices.currency as invoice_currency,
        fact_invoices.fx_rate as invoice_currency_fx_rate,
        ic.invoice_component_type,
        ic.invoice_component_amount,
        fact_invoices.is_paid as is_invoice_paid,
        fact_invoices.paid_at as invoice_paid_at,
        off.invoice_id is not null as is_offycle,
        off.payroll_event_external_id as off_cycle_payroll_event_external_id,
        iff(is_offycle = false, pc.start_at::date, fact_invoices.paid_at::date) as start_plain_date, --coalesce to get date for off cycle
        iff(is_offycle = false, pc.end_at::date, fact_invoices.paid_at::date) as end_plain_date --coalesce to get date for off cycle

    from invoice_components as ic
        inner join fact_invoices
            on ic.invoice_id = fact_invoices.invoice_id
        left join {{ ref('fact_invoices_payment_cycles') }} as ipc -- to get payment cycle iD
            on ic.invoice_id = ipc.invoice_id
        left join {{ ref('fact_payment_cycle') }} as pc -- to get cycle START and END dates
            on ipc.payment_cycle_id = pc.payment_cycle_id
        left join off_cycles as off
            on ic.invoice_id = off.invoice_id
    where
        fact_invoices.is_paid = true
        and fact_invoices.issued_at >= '2024-01-01' -- reconciliation for invoices issued from Jan-2024
),

/* splitting invoice cte to join G2N CTEs with different join logic */
invoice_regular_cycle as (
    select * from invoice_components_joined where is_offycle = false
),

invoice_off_cycle as (
    select * from invoice_components_joined where is_offycle = true
),

g2n_regular_cycles as (
    select
        ri.*,
        r.payroll_event_external_id,
        pc.payroll_legal_entity_id,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.payroll_event_type

    from {{ ref('gross_to_net_payroll_report_items') }} as ri
        inner join {{ ref('gross_to_net_payroll_reports') }} as r
            on ri.g2n_report_id = r.g2n_report_id
        inner join {{ ref('fact_payroll_cycles') }} as pc
            on r.payroll_event_external_id = pc.payroll_event_id
    where pc.payroll_event_type = 'REGULAR'
),

g2n_off_cycles as (
    select
        ri.*,
        r.payroll_event_external_id,
        pc.payroll_legal_entity_id,
        pc.payroll_event_type,
        pc.cycle_start_date,
        pc.cycle_end_date

    from {{ ref('gross_to_net_payroll_report_items') }} as ri
        inner join {{ ref('gross_to_net_payroll_reports') }} as r
            on ri.g2n_report_id = r.g2n_report_id
        inner join {{ ref('fact_payroll_cycles') }} as pc
            on r.payroll_event_external_id = pc.payroll_event_id
    where pc.payroll_event_type = 'OFFCYCLE'
),

/* joining G2N and invoice for REGULAR cycles */
invoice_joined_regular_g2n as (
    select
        i.*,
        g2nrc.payroll_event_external_id,
        g2nrc.payroll_legal_entity_id,
        g2nrc.payroll_event_type,
        g2nrc.g2n_report_id,
        g2nrc.g2n_report_item_id,
        g2nrc.contract_oid,
        g2nrc.base_salary,
        g2nrc.gross_pay,
        g2nrc.remote_working_expenses,
        g2nrc.expense_reimbursement_not_taxable,
        g2nrc.wage_additions___country_specific,
        g2nrc.eor_ops_employer_contributions,
        g2nrc.bonus___country_specific,
        g2nrc.net_addition,
        g2nrc.eor_ops_vacation_accrual_payout,
        g2nrc.eor_ops_severance_payout,
        g2nrc.private_medical_insurance,
        g2nrc.health_and_safety_training,
        g2nrc._13th_14th_month

    from invoice_regular_cycle as i
        inner join g2n_regular_cycles as g2nrc
            on
                i.contract_id = g2nrc.contract_id
                and i.end_plain_date = g2nrc.cycle_end_date
),

/* joining G2N and invoice for OFF CYCLES */
invoice_g2n_off_cycles as (
    select
        i.*,
        g2noc.payroll_event_external_id,
        g2noc.payroll_legal_entity_id,
        g2noc.payroll_event_type,
        g2noc.g2n_report_id,
        g2noc.g2n_report_item_id,
        g2noc.contract_oid,
        g2noc.base_salary,
        g2noc.gross_pay,
        g2noc.remote_working_expenses,
        g2noc.expense_reimbursement_not_taxable,
        g2noc.wage_additions___country_specific,
        g2noc.eor_ops_employer_contributions,
        g2noc.bonus___country_specific,
        g2noc.net_addition,
        g2noc.eor_ops_vacation_accrual_payout,
        g2noc.eor_ops_severance_payout,
        g2noc.private_medical_insurance,
        g2noc.health_and_safety_training,
        g2noc._13th_14th_month

    from invoice_off_cycle as i
        left join g2n_off_cycles as g2noc
            on
                i.contract_id = g2noc.contract_id
                and i.off_cycle_payroll_event_external_id = g2noc.payroll_event_external_id
),

/* joining all data, regular and off cycle, in one cte */
all_invoices_joined_g2n as (
    select * from invoice_joined_regular_g2n
    union all
    select * from invoice_g2n_off_cycles
),

/* creating reconciliation fields, comparing invoice with g2n */
reconciliation_eor_chile as (
    select
            --- General fields
        {{ dbt_utils.generate_surrogate_key(['  date_spine.first_day_of_month',
                                                'ig2n.contract_id',
                                                'ig2n.invoice_id',
                                                'ig2n.g2n_report_item_id',
                                                'ig2n.invoice_component_type']) }}
            as unique_key,
        date_spine.first_day_of_month,

        --- Contract fields
        ig2n.contract_id,
        ig2n.contract_oid,

        --- Payroll fields
        ig2n.payroll_legal_entity_id,
        le.legal_entity_name,
        ig2n.g2n_report_id,
        ig2n.g2n_report_item_id,
        ig2n.payroll_event_external_id,
        ig2n.payroll_event_type,
        ig2n.start_plain_date,
        ig2n.end_plain_date,

        --- Invoice fields
        ig2n.invoice_id,
        ig2n.invoice_oid,
        ig2n.invoice_currency,
        ig2n.invoice_currency_fx_rate,
        ig2n.is_invoice_paid,
        ig2n.invoice_paid_at,

        --- Reconciliation fields
        ig2n.invoice_component_type,
        ig2n.invoice_component_amount,
        case
            when
                ig2n.invoice_component_type = 'total'
                then
                    ig2n.eor_ops_employer_contributions
                    + ig2n.gross_pay -- gross pay = base salary + wage additions country specific
                    + ig2n.net_addition
                    + ig2n.remote_working_expenses
                    + ig2n.expense_reimbursement_not_taxable
                    + ig2n.health_and_safety_training
                    + ig2n.eor_ops_vacation_accrual_payout
                    + ig2n.eor_ops_severance_payout

            when ig2n.invoice_component_type = 'allowance' then ig2n.remote_working_expenses + ig2n.net_addition
            when
                ig2n.invoice_component_type = 'employer_cost'
                then (ig2n.wage_additions___country_specific + ig2n.eor_ops_employer_contributions + ig2n.health_and_safety_training)
            when ig2n.invoice_component_type = 'expense' then ig2n.expense_reimbursement_not_taxable
            when ig2n.invoice_component_type = 'work' then ig2n.base_salary
            when ig2n.invoice_component_type = 'bonus' then ig2n.bonus___country_specific
            when ig2n.invoice_component_type = 'health_allowance' then ig2n.private_medical_insurance
            when ig2n.invoice_component_type = 'accrued_holiday' then ig2n.eor_ops_vacation_accrual_payout
            when ig2n.invoice_component_type = 'severance' then ig2n.eor_ops_severance_payout
            when ig2n.invoice_component_type = '13th_14th_month_salary' then ig2n._13th_14th_month
            else 0
        end as g2n_amount,

        ig2n.invoice_component_amount - coalesce(g2n_amount, 0) as diff_invoice_g2n,
        round(diff_invoice_g2n / ig2n.invoice_currency_fx_rate, 2) as diff_invoice_g2n_usd,

        case
            when diff_invoice_g2n = 0 then 'invoiced_correctly'
            when diff_invoice_g2n > 0 then 'over_invoiced'
            when diff_invoice_g2n < 0 then 'under_invoiced'
        end as reconciliation_status

    from date_spine
        inner join all_invoices_joined_g2n as ig2n
            on date_spine.first_day_of_month = date_trunc(month, ig2n.start_plain_date)
        inner join {{ ref('dim_legal_entity') }} as le
            on ig2n.payroll_legal_entity_id = le.legal_entity_id
    where ig2n.payroll_legal_entity_id = '27670'
),

final as (
    select
        --- General fields
        unique_key,
        first_day_of_month,

        --- Contract fields
        contract_id,
        contract_oid,

        --- Payroll fields
        payroll_legal_entity_id,
        legal_entity_name,
        g2n_report_id,
        g2n_report_item_id,
        payroll_event_external_id,
        payroll_event_type,
        start_plain_date,
        end_plain_date,

        --- Invoice fields
        invoice_id,
        invoice_oid,
        invoice_currency,
        invoice_currency_fx_rate,
        is_invoice_paid,
        invoice_paid_at,

        --- Reconciliation fields
        invoice_component_type,
        to_decimal(invoice_component_amount, 38, 2) as invoice_component_amount,
        to_decimal(g2n_amount, 38, 2) as g2n_amount,
        to_decimal(diff_invoice_g2n, 38, 2) as diff_invoice_g2n,
        to_decimal(diff_invoice_g2n_usd, 38, 2) as diff_invoice_g2n_usd,
        reconciliation_status

    from reconciliation_eor_chile
)

select *
from final
