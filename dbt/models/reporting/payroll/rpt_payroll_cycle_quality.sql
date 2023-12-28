-- rpt_payroll_cycle_quality.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['bi_daily']
) }}

with payslips_on_time as (
    select
        payroll_event_external_id,
        count_if(published_at::date <= expected_payslips_published_date::date) as count_payslips_published_on_time
    from {{ ref('fact_payslips') }}
    where published_at is not null
    group by 1
),

payroll_cycles as (
    select
        pc.payroll_event_id,
        pc.payroll_cycle_reference,
        le.country_code,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.last_payroll_submitted_at,
        pc.last_payroll_approved_at,
        count(distinct payslips.payslip_id) as count_payslips,
        sum(
            iff(payslips.deleted_at is not null and payslips.published_at is not null, 1, 0)
        ) as count_payslips_deleted_after_publishing,
        max(pot.count_payslips_published_on_time) as count_payslips_published_on_time
    from
        {{ ref('fact_payroll_cycles') }} as pc
        left join {{ ref('dim_legal_entity') }} as le
            on pc.payroll_legal_entity_id = le.legal_entity_id
        left join {{ ref('stg_deel_public__payslips') }} as payslips
            on pc.payroll_event_id = payslips.payroll_event_external_id
        left join payslips_on_time as pot
            on pc.payroll_event_id = pot.payroll_event_external_id
    group by all
),

-- payroll zd ticket counts by creation month and country code
zendesk_payroll_tickets as (
    select
        date_trunc(month, t.created_at) as month,
        d.alpha_2 as country,
        sum(iff(t.custom_domain = 'Payroll Payslips', 1, 0)) as count_payslip_tickets,
        sum(iff(t.custom_domain = 'Payroll Calculations', 1, 0)) as count_payroll_calcs_tickets,
        sum(iff(t.custom_domain = 'Payroll Invoices', 1, 0)) as count_payroll_invoices_tickets,
        sum(iff(t.custom_domain = 'Payroll Adjustments', 1, 0)) as count_payroll_adjustments_tickets,
        sum(iff(t.custom_domain = 'Payroll Payouts', 1, 0)) as count_payroll_payouts_tickets,
        count(*) as count_total_tickets
    from
        {{ ref('zendesk_support_deel__tickets') }} as t
        left join {{ ref('countries') }} as d
            on t.custom_employee_country = d.zendesk_employee_country
    where
        t.domain_product_team_mapping in ('Payroll', 'Global Payroll')
        and t.custom_domain in ('Payroll Payslips', 'Payroll Calculations', 'Payroll Invoices', 'Payroll Payouts', 'Payroll Adjustments')
    group by 1, 2
),

-- count of payslips by cycle start month and country code
payslips_by_cycle_month as (
    select
        date_trunc(month, fp.cycle_start) as cycle_month,
        c.country,
        count(distinct fp.payslip_id) as count_payslips
    from
        {{ ref('fact_payslips') }} as fp
        left join {{ ref('int_contracts') }} as c
            on fp.contract_oid = c.contract_oid
    where fp.published_at is not null
    group by 1, 2
),

tickets_per_payslip_by_month_country as (
    select
        p.cycle_month,
        p.country,
        p.count_payslips,
        round(coalesce(z.count_total_tickets / p.count_payslips, 0), 2) as tickets_per_payslip,
        z.count_total_tickets,
        z.count_payslip_tickets,
        z.count_payroll_calcs_tickets,
        z.count_payroll_invoices_tickets,
        z.count_payroll_adjustments_tickets,
        z.count_payroll_payouts_tickets
    from
        payslips_by_cycle_month as p
        left join zendesk_payroll_tickets as z
            on
                p.cycle_month = z.month
                and p.country = z.country
),

-- PCC messages per event / payslip
pcc_messages as (
    select
        psm.payroll_event_id,
        count(distinct psm.payroll_support_request_message_id) as count_pcc_messages_per_cycle,
        count(distinct case when z.last_chat_load_root_cause ilike '%missing%' then psm.payroll_support_request_message_id end)
            as error_pcc_messages_per_cycle,
        count_pcc_messages_per_cycle / count(distinct psm.affected_employee_contract_id) as count_messages_per_contract_per_cycle
    from
        {{ ref('payroll_support_messages') }} as psm
        left join {{ ref('zendesk_support_deel__tickets') }} as z
            on psm.zendesk_ticket_id = z.ticket_id
    where
        psm.payroll_step in ('PAYROLL_PACKAGE', 'PAYROLL_SUBMISSION')
        and psm.affected_employee_contract_id is not null
    group by 1
),

-- Adjusted Payroll Report Item logic - CTE 1
count_items_changed as ( -- count of payroll items that were changed
    select
        employment_payroll_event_id,
        max(updated_at) as last_updated_at,
        count(distinct payroll_report_item_id) as count_updated_items
    from {{ ref('stg_deel_employment__payroll_report_items') }}
    where last_change_by is not null
    group by 1
),

-- Adjusted Payroll Report Item logic - CTE 2
items_by_payroll_event as ( -- getting number of updated items per contract id and payroll event id
    select
        pri.value as contract_oid,
        pe.payroll_event_id,
        max(count_items_changed.last_updated_at) as last_updated_at,
        sum(count_items_changed.count_updated_items) as items_adjusted_on_payslip
    from
        {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
        left join {{ ref('stg_deel_employment__payroll_events') }} as pe
            on epe.payroll_event_id = pe.payroll_event_id
        left join {{ ref('stg_deel_employment__payroll_report_items') }} as pri
            on epe.employment_payroll_event_id = pri.employment_payroll_event_id
        left join {{ ref('stg_deel_employment__payroll_report_columns') }} as prc
            on pri.payroll_report_column_id = prc.payroll_report_column_id
        left join count_items_changed
            on epe.employment_payroll_event_id = count_items_changed.employment_payroll_event_id
    where prc.system_name = 'CONTRACT_OID'
    group by 1, 2
),

-- Adjusted Payroll Report Item logic - CTE 3
adjustments_per_payslip as (
    select
        i.payroll_event_id,
        sum(case
            when coalesce(dateadd(day, 7, i.last_updated_at) > fp.expected_payslips_published_date, false) = true then 1
            else 0
        end) as count_payslips_with_items_adjusted_within_7_day_window,
        sum(i.items_adjusted_on_payslip) as count_items_adjusted_on_payslip
    from
        {{ ref('fact_payslips') }} as fp
        inner join items_by_payroll_event as i
            on
                fp.contract_oid = i.contract_oid
                and fp.payroll_event_external_id = i.payroll_event_id
    where
        i.last_updated_at is not null
        and coalesce(dateadd(day, 7, i.last_updated_at) > fp.expected_payslips_published_date, false) = true
    group by 1
),

-- Corrected Payroll Packages
corrected_payslip_packages as (
    select
        payroll_event_external_id,
        count(distinct payroll_package_id) as count_payslip_packages,
        sum(case when is_correction = 'true' then 1 else 0 end) as count_corrected_payslip_packages
    from
        {{ ref('stg_deel_public__payroll_packages') }}
    where
        package_type in ('payslips', 'GPPayslips')
        and payroll_event_external_id is not null
    group by 1
),

final as (
    select
        -- Payroll Cycle Dimensions
        pc.payroll_event_id,
        pc.payroll_cycle_reference,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.last_payroll_submitted_at,
        pc.last_payroll_approved_at,

        -- Payslip Metrics
        pc.count_payslips,
        coalesce(pc.count_payslips_published_on_time, 0) as count_payslips_published_on_time,
        coalesce(pc.count_payslips_deleted_after_publishing, 0) as count_payslips_deleted_after_publishing,

        -- Payroll Package Metrics
        cpp.count_payslip_packages,
        cpp.count_corrected_payslip_packages,

        -- Adjustment Metrics
        coalesce(adj.count_payslips_with_items_adjusted_within_7_day_window, 0) as count_payslips_with_items_adjusted_within_7_day_window,
        coalesce(adj.count_items_adjusted_on_payslip, 0) as count_items_adjusted_on_payslip,

        -- PCC Metrics
        coalesce(pcc.count_pcc_messages_per_cycle, 0) as count_pcc_messages_per_cycle,
        coalesce(pcc.error_pcc_messages_per_cycle, 0) as error_pcc_messages_per_cycle,
        coalesce(pcc.count_messages_per_contract_per_cycle, 0) as count_messages_per_contract_per_cycle,

        -- Zendesk Ticket Metrics
        coalesce(zd_tickets.tickets_per_payslip, 0) as avg_tickets_per_payslip,

        -- Custom Booleans for Summary Metrics
        coalesce(pc.count_payslips = pc.count_payslips_published_on_time, false) as was_cycle_ontime,
        coalesce(
            coalesce(pc.count_payslips_deleted_after_publishing, 0) = 0
            and coalesce(adj.count_payslips_with_items_adjusted_within_7_day_window, 0) = 0,
            false
        ) as was_cycle_accurate,
        coalesce(count_pcc_messages_per_cycle > 0, false) as has_customer_contact,
        coalesce(error_pcc_messages_per_cycle > 0, false) as has_pcc_error

    from
        payroll_cycles as pc
        left join pcc_messages as pcc
            on pc.payroll_event_id = pcc.payroll_event_id
        left join adjustments_per_payslip as adj
            on pc.payroll_event_id = adj.payroll_event_id
        left join tickets_per_payslip_by_month_country as zd_tickets
            on
                date_trunc(month, pc.cycle_start_date) = zd_tickets.cycle_month
                and pc.country_code = zd_tickets.country
        left join corrected_payslip_packages as cpp
            on pc.payroll_event_id = cpp.payroll_event_external_id
)

select *
from final
