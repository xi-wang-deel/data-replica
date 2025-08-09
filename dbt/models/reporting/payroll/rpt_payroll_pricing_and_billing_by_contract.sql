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
        inp.total_employees,
        inp.starters,
        inp.leavers
    from
        {{ ref('stg_deel_billing__fee_billing_inputs') }} as finput
        -- idempotency_key is the payroll event id when the billing input is for GP regular cycle
        left join {{ ref('fact_payroll_cycles') }} as pe on finput.idempotency_key = pe.payroll_event_id
        left join {{ ref('stg_deel_public__gp_invoice_inputs') }} as inp on pe.payroll_event_id = inp.payroll_event_id
        -- invoice's sequence id is the fee billing invoice id in the billing input
        left join {{ ref('stg_deel_billing__fee_billing_invoices') }} as fbi on finput.fee_billing_invoice_id = fbi.sequence_id
        left join {{ source('ddd_invoices', 'fact_invoice_line_items_source') }} as i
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

his_pricing as (
    select
        pc.legal_entity_id,
        pc.currency,
        pc.pricing_order,
        pc.effective_from,
        pc.effective_to,
        p.is_new_pricing,
        pc.employee_service_fee, --fees for new pricing
        pc.software_fee, --fees for new pricing
        pc.minimum_monthly_fee,
        bc.breakpoint_sequence,
        bc.platform_fee,
        bc.fee_starter,
        bc.fee_leaver,
        case when p.is_new_pricing = false then bc.platform_fee else (pc.employee_service_fee + pc.software_fee) end as fee,
        bc.lower_bound_contracts_count,
        bc.upper_bound_contracts_count
    from {{ ref('int_gp_pricing_changelogs') }} as pc
        left join {{ ref('int_gp_pricing_breakpoint_changelogs') }} as bc
            on pc.unique_key = bc.int_gp_pricing_changelog_unique_key
        left join {{ ref('dim_gp_pricing') }} as p
            on pc.legal_entity_id = p.legal_entity_id
),

agg_contracts as (
    select
        pp.payroll_event_id,
        pp.payroll_legal_entity_id,
        pp.payroll_event_type,
        pp.cycle_start_date,
        pp.cycle_end_date,
        pp.cycle_state,
        count(distinct pp.contract_oid) as contracts_in_cycle
    from {{ ref('fact_payroll_processing') }} as pp
        left join {{ ref('fact_admin_tags') }} as t
            on pp.payroll_organization_id = t.organization_id
    where
        pp.experience_type = 'GP'
        and pp.has_embedded_payroll_enabled = false
        and pp.net_pay is not null
        and pp.last_payslip_published_at is not null
        and pp.cycle_start_date >= '2024-01-01'
        and pp.payroll_event_type = 'REGULAR'
        and (t.is_pay_group is null or t.is_pay_group = false)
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
    select distinct
        report.*,
        pricing.is_new_pricing,
        pricing.fee

    from contracts_number as report
        left join his_pricing as pricing
            on
                report.payroll_legal_entity_id = pricing.legal_entity_id
                and report.cycle_start_date between pricing.effective_from and pricing.effective_to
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
    ac.contracts_in_cycle,
    b.total_employees,
    p.fee,
    b.starters,
    p.fee_starter,
    b.leavers,
    p.fee_leaver,
    (b.starters * p.fee_starter) + (b.leavers * p.fee_leaver) + (b.total_employees * p.fee) as expected_total_fee_per_cycle,
    p.minimum_monthly_fee,
    coalesce(((b.starters * p.fee_starter) + (b.leavers * p.fee_leaver) + (b.total_employees * p.fee)) < p.minimum_monthly_fee, false)
        as is_minimum_monthly_fee,
    -- b.amount_usd_per_cycle / coalesce(nullif(b.total_employees, 0), ac.contracts_in_cycle) as avg_per_emp_invoice,
    b.total_usd / coalesce(nullif(b.total_employees, 0), ac.contracts_in_cycle) as avg_per_emp_invoice,
    pc.avg_fee_per_employee


from agg_contracts as ac
    left join invoice_per_cycle as b
        on ac.payroll_event_id = b.payroll_event_id
    left join pricing_per_contract as pc
        on b.payroll_event_id = pc.payroll_event_id
    left join his_pricing as p
        on
            ac.payroll_legal_entity_id = p.legal_entity_id
            and ac.cycle_start_date between p.effective_from and p.effective_to
            and ac.contracts_in_cycle between p.lower_bound_contracts_count and p.upper_bound_contracts_count

qualify row_number() over (partition by ac.payroll_event_id order by ac.cycle_start_date desc) = 1
