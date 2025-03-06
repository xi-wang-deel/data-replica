-- rpt_payroll_pricing_and_billing_by_contract.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['bi_daily']
) }}

with all_invoices as (
    select
        finput.idempotency_key as payroll_event_id,
        finput.input_type,
        fbi.invoice_issue_date,
        fbi.billing_type,
        pe.cycle_start_date,
        pe.cycle_end_date,
        pe.cycle_state,
        pe.payroll_event_type,
        i.invoice_id as invoice_oid,
        inv.invoice_id,
        pe.payroll_legal_entity_id,
        i.invoice_status,
        i.type as invoice_type,
        i.description as invoice_line_item_description,
        i.invoice_currency,
        i.total_usd,
        inp.total_employees
    from
        {{ ref('stg_deel_billing__fee_billing_inputs') }} as finput
        -- invoice's sequence id is the fee billing invoice id in the billing input
        left join {{ ref('stg_deel_billing__fee_billing_invoices') }} as fbi on finput.fee_billing_invoice_id = fbi.sequence_id
        left join {{ ref('stg_deel_public__gp_invoice_inputs') }} as inp on finput.fee_billing_input_id = inp.gp_invoice_inputs_id
        -- idempotency_key is the payroll event id when the billing input is for GP regular cycle
        left join {{ ref('fact_payroll_cycles') }} as pe on finput.idempotency_key = pe.payroll_event_id
        left join {{ ref('fact_invoice_line_items_source') }} as i
            on
                fbi.invoice_oid = i.invoice_id
        left join {{ ref('looker_dim_invoices') }} as inv
            on i.invoice_id = inv.invoice_oid
    where
        -- Only looking at regular cycle fee and funding statement fee for GP
        finput.input_type in ('GP_REGULAR_CYCLE', 'GP_FUNDING_STATEMENT')
        -- Only looking at employee fee line item
        and i.type in ('GP_PAYROLL_EMPLOYEE_FEE', 'US_PAYROLL_EMPLOYEE_FEE')
    order by i.invoice_id, pe.payroll_event_id, inv.recipient_legal_entity_id
),

count_cycles as (
    select
        invoice_oid,
        invoice_id,
        payroll_legal_entity_id,
        count(distinct payroll_event_id) as count_cycles_in_invoice
    from all_invoices
    group by all
),

invoice_per_cycle as (
    select
        a.*,
        c.count_cycles_in_invoice,
        a.total_usd / c.count_cycles_in_invoice as amount_usd_per_cycle
    from all_invoices as a
        left join count_cycles as c
            on a.invoice_id = c.invoice_id
),

prep_pricing as (
    select
        p.*,
        ((p.upper_bound_contracts_count - p.lower_bound_contracts_count) + 1) as range_number_contracts

    from {{ ref('dim_gp_pricing') }} as p
),

gp_pricing as ( -- 1 entity : N rows
    select
        pricing_id,
        is_new_pricing,
        legal_entity_id,
        breakpoint_sequence,
        currency,
        minimum_monthly_fee,
        platform_fee_discount,
        fee_starter,
        fee_leaver,
        platform_fee,
        employee_service_fee,
        lower_bound_contracts_count,
        upper_bound_contracts_count,
        range_number_contracts,
        lag(upper_bound_contracts_count) over (partition by legal_entity_id order by breakpoint_sequence asc)
            as lag_upper_limit_contract_count
    from prep_pricing
),

agg_contracts as (
    select
        payroll_event_id,
        payroll_legal_entity_id,
        payroll_event_type,
        cycle_start_date,
        cycle_end_date,
        cycle_state,
        count(distinct contract_oid) as contracts_in_cycle
    from {{ ref('fact_payroll_processing') }}
    where
        experience_type = 'GP'
        and net_pay is not null
        and last_payslip_published_at is not null
        and cycle_start_date >= '2024-01-01'
        and payroll_event_type = 'REGULAR'
    group by all
),

contracts_number as (
    select
        payroll_event_id,
        cycle_start_date,
        cycle_end_date,
        payroll_legal_entity_id,
        contract_oid,
        row_number() over (partition by payroll_event_id order by cycle_start_date) as contract_number
    from {{ ref('fact_payroll_processing') }}
    where
        experience_type = 'GP'
        and net_pay is not null
        -- Wanted to start with newer cycles first then QA
        and cycle_start_date >= '2024-01-01'
        and last_payslip_published_at is not null
),

prep_forecast_total_contract as (
    select
        report.*,
        pricing.is_new_pricing,
        case when pricing.is_new_pricing = false then pricing.platform_fee else pricing.employee_service_fee end as fee

    from contracts_number as report
        left join gp_pricing as pricing
            on
                report.payroll_legal_entity_id = pricing.legal_entity_id
                and report.contract_number between pricing.lower_bound_contracts_count and pricing.upper_bound_contracts_count
),

avg_per_contract as (
    select
        payroll_event_id,
        count(distinct contract_oid) as count_contracts,
        sum(fee) / count(distinct contract_oid) as avg_fee_per_employee

    from prep_forecast_total_contract
    group by payroll_event_id
),

pricing_per_contract as (
    select
        con.*,
        a.avg_fee_per_employee
    from prep_forecast_total_contract as con
        left join avg_per_contract as a
            on con.payroll_event_id = a.payroll_event_id
)

select distinct
    ac.payroll_event_id,
    ac.payroll_legal_entity_id,
    ac.cycle_start_date,
    ac.cycle_end_date,
    ac.cycle_state,
    ac.payroll_event_type,
    b.invoice_oid,
    b.invoice_id,
    b.invoice_status,
    b.invoice_type,
    b.invoice_line_item_description,
    b.total_usd,
    b.count_cycles_in_invoice,
    b.amount_usd_per_cycle,
    ac.contracts_in_cycle,
    b.total_employees,
    b.amount_usd_per_cycle / coalesce(ac.contracts_in_cycle, nullif(b.total_employees, 0)) as avg_per_emp_invoice,
    pc.avg_fee_per_employee

from agg_contracts as ac
    left join invoice_per_cycle as b
        on ac.payroll_event_id = b.payroll_event_id
    left join pricing_per_contract as pc
        on b.payroll_event_id = pc.payroll_event_id
