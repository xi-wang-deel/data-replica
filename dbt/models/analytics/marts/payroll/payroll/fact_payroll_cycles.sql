-- fact_payroll_cycles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'payroll_event_id',
    schema = 'payroll',
    tags = ['hourly'],
) }}

with int_payroll_events as (
    select * from {{ ref('int_payroll_events') }}
),

calendar as (
    select *
    from {{ ref('int_payroll_calendar_steps_mapped') }}
),

gl_log as (
    select
        global_ledger_log_id,
        type
    from {{ ref('stg_deel_employment__global_ledger_logs') }}
),

gross_to_net as (
    select
        payroll_event_external_id,
        employer_cost,
        liabilities,
        net_salaries,
        g2n_created_at,
        g2n_updated_at,
        g2n_total_employees,
        g2n_contracts_discrepancies
    from {{ ref('int_g2n_reports') }}
    where
        has_blocking_errors = false
        and g2n_deleted_at is null
    qualify row_number() over (partition by payroll_event_external_id order by g2n_created_at desc) = 1
),

client_report_contracts as (
    select
        payroll_event_id,
        count(employment_payroll_event_id) as count_client_report_contracts
    from {{ ref('int_deel_employment_payroll_events_joined') }}
    group by payroll_event_id
),

recurring_items as (
    select
        payroll_event_id,
        count_if(has_employee_recurring_items = true) as employments_w_recurring_items,
        sum(active_employee_recurring_items) as total_recurring_items,
        sum(amount_recurring_items) as recurring_items_amount
    from {{ ref('fact_employee_payroll_cycles') }}
    group by payroll_event_id
),

scheduled_publish as (
    select
        payroll_event_id,
        legal_entity_id,
        published_at,
        expected_auto_published_date,
        created_at,
        run_at,
        is_active,
        publishing_type
    from {{ ref('stg_deel_public__auto_publish_settings') }}
),

icp as (
    select *
    from {{ ref('stg_deel_public__icps') }}
),

calendar_comparison as (
    select
        payroll_event_id,
        datediff(day, first_payroll_submitted_at, expected_payroll_submission_date) as payroll_submission_datediff,
        datediff(day, first_payroll_published_at, expected_payroll_publishing_date) as payroll_publishing_datediff,
        datediff(day, first_payroll_approved_at, expected_payroll_approval_date) as payroll_approval_datediff,
        datediff(day, first_payslip_published_at, expected_payslips_published_date) as payslip_published_datediff,
        datediff(day, payment_receipt_date, expected_payment_receipt_date) as payment_receipt_datediff,
        datediff(day, current_date(), expected_payroll_submission_date) as days_till_expected_payroll_submission,
        datediff(day, current_date(), expected_payroll_publishing_date) as days_till_expected_payroll_publishing,
        datediff(day, current_date(), expected_payroll_approval_date) as days_till_expected_payroll_approval,
        datediff(day, current_date(), expected_payslips_published_date) as days_till_expected_payslip_published,
        datediff(day, current_date(), expected_payment_receipt_date) as days_till_expected_payment_receipt_date,
        datediff(hour, first_payroll_submitted_at, first_payroll_prm_uploaded_at) as hours_between_submitted_to_prm_uploaded,
        datediff(hour, first_payroll_prm_uploaded_at, first_payroll_published_at) as hours_between_prm_uploaded_to_published,
        datediff(hour, first_payroll_published_at, first_payroll_approved_at) as hours_between_published_to_approved,

        -- status definition

        case
            when payroll_submission_datediff = 0
                then 'on_time'
            when payroll_submission_datediff > 0
                then 'early'
            when payroll_submission_datediff < 0
                then 'late'
            when expected_payroll_submission_date is null
                then 'missing_calendar'
            when first_payroll_submitted_at is null
                then
                    case
                        when days_till_expected_payroll_submission = 0
                            then 'due_today'
                        when days_till_expected_payroll_submission < 0
                            then 'overdue'
                        when days_till_expected_payroll_submission > 0
                            then 'due_later'
                    end
        end as payroll_submission_status,

        case
            when payroll_publishing_datediff = 0
                then 'on_time'
            when payroll_publishing_datediff > 0
                then 'early'
            when payroll_publishing_datediff < 0
                then 'late'
            when expected_payroll_publishing_date is null
                then 'missing_calendar'
            when first_payroll_published_at is null
                then
                    case
                        when days_till_expected_payroll_publishing = 0
                            then 'due_today'
                        when days_till_expected_payroll_publishing < 0
                            then 'overdue'
                        when days_till_expected_payroll_publishing > 0
                            then 'due_later'
                    end
        end as payroll_publishing_status,

        case
            when payroll_approval_datediff = 0
                then 'on_time'
            when payroll_approval_datediff > 0
                then 'early'
            when payroll_approval_datediff < 0
                then 'late'
            when expected_payroll_approval_date is null
                then 'missing_calendar'
            when first_payroll_approved_at is null
                then
                    case
                        when days_till_expected_payroll_approval = 0
                            then 'due_today'
                        when days_till_expected_payroll_approval < 0
                            then 'overdue'
                        when days_till_expected_payroll_approval > 0
                            then 'due_later'
                    end
        end as payroll_approval_status,

        case
            when payslip_published_datediff = 0
                then 'on_time'
            when payslip_published_datediff > 0
                then 'early'
            when payslip_published_datediff < 0
                then 'late'
            when days_till_expected_payslip_published is null
                then 'missing_calendar'
            when first_payslip_published_at is null
                then
                    case
                        when days_till_expected_payslip_published = 0
                            then 'due_today'
                        when days_till_expected_payslip_published < 0
                            then 'overdue'
                        when days_till_expected_payslip_published > 0
                            then 'due_later'
                    end
        end as payslip_publishing_status,

        case
            when payment_receipt_datediff = 0
                then 'on_time'
            when payment_receipt_datediff > 0
                then 'early'
            when payment_receipt_datediff < 0
                then 'late'
            when days_till_expected_payment_receipt_date is null
                then 'missing_calendar'
            when payment_receipt_date is null
                then
                    case
                        when days_till_expected_payment_receipt_date = 0
                            then 'due_today'
                        when days_till_expected_payment_receipt_date < 0
                            then 'overdue'
                        when days_till_expected_payment_receipt_date > 0
                            then 'due_later'
                    end
        end as payment_receipt_status

    from calendar
),

legal_entity as (
    select
        legal_entity_id,
        organization_id
    from {{ ref('dim_legal_entity') }}
),

first_g2n_variance as (
    select
        payroll_event_id,
        min(variance_created_at) as first_g2n_variance_created_at,
        min(variance_explanation_created_at) as first_g2n_variance_explained_at
    from {{ ref('int_g2n_report_items_variance') }}
    group by payroll_event_id
),

/* CTEs to get list of prm and prm backup per country */
prep_prms as (
    select
        country_code,
        manager_type,
        date_month,
        listagg(distinct deel_work_email, ' | ') within group (order by deel_work_email) as list
    from {{ ref('int_prm_cfm_countries') }}
    where manager_type in ('prm', 'prm_backup')
    group by country_code, manager_type, date_month
),

prms as (
    select
        country_code,
        date_month,
        max(case when manager_type = 'prm' then list end) as prm_list,
        max(case when manager_type = 'prm_backup' then list end) as prm_backup_list
    from prep_prms
    group by country_code, date_month
),
/* End of CTEs to get list of prm and prm backup per country */

zendesk_payroll_tickets as (
    select
        date_trunc(month, t.created_at) as month,
        d.alpha_2 as country,
        count_if(t.zd_rc_0_domain = 'Payroll Payslips') as count_payslip_tickets,
        count_if(t.zd_rc_0_domain = 'Payroll Calculations') as count_payroll_calcs_tickets,
        count_if(t.zd_rc_0_domain = 'Payroll Invoices') as count_payroll_invoices_tickets,
        count_if(t.zd_rc_0_domain = 'Payroll Adjustments') as count_payroll_adjustments_tickets,
        count_if(t.zd_rc_0_domain = 'Payroll Payouts') as count_payroll_payouts_tickets,
        count(*) as count_total_tickets
    from
        {{ ref('zendesk_support_deel__tickets') }} as t
        left join {{ ref('stg_seeds_countries') }} as d
            on t.employee_country = d.zendesk_employee_country
    where
        t.zd_rc_0_product_team in ('Payroll', 'Global Payroll')
        and t.zd_rc_0_domain in ('Payroll Payslips', 'Payroll Calculations', 'Payroll Invoices', 'Payroll Payouts', 'Payroll Adjustments')
    group by month, country
),

/* Last ICP G2N Upload Timestamp */

last_icp_g2n as (
    select
        payroll_event_external_id,
        max(created_at) as last_icp_g2n_uploaded_at,
        min(created_at) as first_icp_g2n_uploaded_at
    from {{ ref('payroll_packages') }}
    where package_type = 'G2N'
    group by payroll_event_external_id
),

/* PCC cycle activity status */
last_cycle_activity as (
    select
        c.cycle_id as payroll_event_id,
        ca.action_by_id as last_status_changed_by_id,
        ca.action_at as last_status_changed_at,
        ca.is_active,
        case when ca.is_active = true then 'activate' else 'deactivate' end as last_cycle_status_action
    from {{ ref('stg_deel_payroll_control_center__cycle_activity') }} as ca
        left join {{ ref('stg_deel_payroll_control_center__payroll_tracking_cycles') }} as c
            on ca.tracking_cycle_id = c.pcc_payroll_tracking_cycles_id
    qualify row_number() over (partition by ca.tracking_cycle_id order by ca.action_at desc nulls last) = 1
),

pcc_cycle_dimensions as (
    select
        cycle_id,
        is_active as is_cycle_active
    from {{ ref('stg_deel_payroll_control_center__payroll_tracking_cycles') }}
),

funding as (
    select * from {{ ref('stg_deel_public__payroll_funding') }}
    /* one cycle with 2 non deleted funding records. Qualify to get the record with most recent update_at */
    qualify row_number() over (partition by payroll_event_external_id order by funding_updated_at desc) = 1
),

data_contracts_changed as (
    select
        pe.payroll_event_id,
        count(*) as count_data_changes_in_contracts
    from {{ ref('data_changes_management_logs') }} as dc
        left join {{ ref('int_deel_employment_payroll_events_joined') }} as pe
            on dc.employee_contract_oid = pe.contract_oid and dc.synced_at::date >= pe.cycle_start_date and dc.synced_at::date <= pe.cycle_end_date
    where
        dc.status = 'UPDATED'
        and pe.payroll_event_id is not null
    group by all
),

employee_status as (
    select
        payroll_event_id,
        count(distinct case when employee_status = 'starter' then contract_oid end) as count_starter_contracts,
        count(distinct case when employee_status = 'leaver' then contract_oid end) as count_leaver_contracts
    from {{ ref('int_deel_employment_payroll_events_joined') }}
    group by all
),

pre_submission_documents as (
    select
        payroll_event_external_id,
        count(distinct client_payroll_input_file_id) as count_pre_submission_documents
    from {{ ref('dim_gp_client_input_files') }}
    where file_status = 'ACTIVE'
    group by all
),

expenses as (
    select
        payroll_event_id,
        count(distinct contract_id) as count_contracts_with_expense
    from {{ ref('stg_deel_public__expense_requests') }}
    where status = 'APPROVED'
    group by all
),

payroll_packages as (
    select
        pp.payroll_event_external_id,
        max(case when pp.package_type = 'timeoffReport' then 1 else 0 end) as has_time_off_report,
        max(case when cd.document_name = 'Pension' then 1 else 0 end) as has_pension_report,
        max(case when cd.document_name = 'Timesheet Summary' then 1 else 0 end) as has_timesheet_report
    from {{ ref('payroll_packages') }} as pp
        left join {{ ref('fact_gp_customer_deliverables') }} as cd
            on pp.customer_deliverable_id = cd.customer_deliverable_id
    group by all
),

/*
    Checking the quality of payroll calendar data to guide the operations team in correcting it. Flag for:
     1. payroll cycle without calendar ID
     2. payroll calendar with incorrect date order
     3. payroll cycle with calendar date 61 or more days after cycle start date
     4. payroll cycle with calendar date before cycle start date
    The ctes to check calendar dates will be divided in two: one for EOR and another for non-EOR payroll because EOR entities don't have all calendar dates, eg expected payroll package approval and funding date
    In future the CTE logic should be moved to a calendar DBT model
*/
{% set calendar_dates =
    [
        'expected_payroll_submission_date',
        'expected_payroll_publishing_date',
        'expected_payroll_approval_date',
        'expected_payroll_funding_date',
        'expected_payslips_published_date',
        'expected_pay_date'
    ] %}

{% set eor_calendar_dates =
    [
        'expected_payroll_submission_date',
        'expected_payroll_publishing_date',
        'expected_payslips_published_date',
        'expected_pay_date'
    ] %}

check_calendar_quality_exclude_eor as (
    select
        pe.payroll_event_id,
        iff( --noqa
            {% for dates in calendar_dates %}
                calendar.{{ dates }} is null or --noqa
            {% endfor %}
            calendar.payroll_calendar_id is null,
            true,
            false
        ) as is_missing_payroll_calendar,

        -- checking payroll cycle with calendar date 61 or more days after cycle start date.
        -- threshold defined by stakeholder
        case
            {% for dates in calendar_dates %}
                when coalesce(datediff(day, calendar.cycle_start_date, calendar.{{ dates }}) >= 61, 0) then true
            {% endfor %}
            else false
        end as has_calendar_date_above_threshold,

        -- checking payroll cycle with calendar date before cycle start date
        case
            {% for dates in calendar_dates %}
                when coalesce(datediff(day, calendar.cycle_start_date, calendar.{{ dates }}) <= -30, 0) then true
            {% endfor %}
            else false
        end as has_calendar_date_before_start_date,

        /*
            Calendar dates should follow a order which depends on who is responsible for paying the employees (DEEL or SELF)
            Flag below identify if the calendar associated to a cycle is following the right order.
        */

        case
            when pe.payroll_payment_method = 'DEEL'
                then
                    -- need to coalesce because one or more calendar dates can be null, although they should have a value of
                    coalesce(
                        calendar.expected_payroll_publishing_date::date < calendar.expected_payroll_submission_date::date
                        or calendar.expected_payroll_approval_date::date < calendar.expected_payroll_publishing_date::date
                        or calendar.expected_payroll_funding_date::date < calendar.expected_payroll_approval_date::date
                        or calendar.expected_payslips_published_date::date < calendar.expected_payroll_funding_date::date
                        or calendar.expected_pay_date::date < calendar.expected_payslips_published_date::date, false
                    )
            else
                -- need to coalesce because one or more calendar dates can be null, although they should have a value of
                coalesce(
                    calendar.expected_payroll_publishing_date::date < calendar.expected_payroll_submission_date::date
                    or calendar.expected_payroll_approval_date::date < calendar.expected_payroll_publishing_date::date
                    or calendar.expected_payslips_published_date::date < calendar.expected_payroll_approval_date::date
                    or calendar.expected_pay_date::date < calendar.expected_payslips_published_date::date, false
                )
        end as is_payroll_calendar_wrong_order,

        is_missing_payroll_calendar
        or has_calendar_date_above_threshold
        or has_calendar_date_before_start_date
        or is_payroll_calendar_wrong_order as has_payroll_calendar_issue

    from int_payroll_events as pe
        left join calendar
            on pe.payroll_event_id = calendar.payroll_event_id
    where pe.experience_type != 'EOR'
),

check_calendar_quality_only_eor as (
    select
        pe.payroll_event_id,
        iff( --noqa
            {% for dates in eor_calendar_dates %}
                calendar.{{ dates }} is null or --noqa
            {% endfor %}
            calendar.payroll_calendar_id is null,
            true,
            false
        ) as is_missing_payroll_calendar,

        -- checking payroll cycle with calendar date 61 or more days after cycle start date.
        -- threshold defined by stakeholder
        case
            {% for dates in eor_calendar_dates %}
                when coalesce(datediff(day, calendar.cycle_start_date, calendar.{{ dates }}) >= 61, 0) then true
            {% endfor %}
            else false
        end as has_calendar_date_above_threshold,

        -- checking payroll cycle with calendar date before cycle start date
        case
            {% for dates in eor_calendar_dates %}
                when coalesce(datediff(day, calendar.cycle_start_date, calendar.{{ dates }}) <= -30, 0) then true
            {% endfor %}
            else false
        end as has_calendar_date_before_start_date,

        /*
            Calendar dates should follow a order which depends on who is responsible for paying the employees (DEEL or SELF)
            Flag below identify if the calendar associated to a cycle is following the right order.
        */

        -- need to coalesce because one or more calendar dates can be null, although they should have a value of
        coalesce(
            calendar.expected_payroll_publishing_date::date < calendar.expected_payroll_submission_date::date
            or calendar.expected_payslips_published_date::date < calendar.expected_payroll_publishing_date::date
            or calendar.expected_pay_date::date < calendar.expected_payslips_published_date::date, false
        ) as is_payroll_calendar_wrong_order,

        is_missing_payroll_calendar
        or has_calendar_date_above_threshold
        or has_calendar_date_before_start_date
        or is_payroll_calendar_wrong_order as has_payroll_calendar_issue

    from int_payroll_events as pe
        left join calendar
            on pe.payroll_event_id = calendar.payroll_event_id
    where pe.experience_type = 'EOR'
),

unioned_calendar_checks as (
    select * from check_calendar_quality_exclude_eor
    union all
    select * from check_calendar_quality_only_eor
),

/* end of CTEs with logic to check the data quality of calendar dates */

first_regular_approval_cycles as (
    select pe.payroll_event_id
    from int_payroll_events as pe
        inner join calendar as c
            on pe.payroll_event_id = c.payroll_event_id
    where
        c.first_payroll_approved_at is not null
        and pe.payroll_event_type = 'REGULAR'
    qualify row_number() over (partition by pe.payroll_legal_entity_id order by pe.cycle_start_date asc) = 1
),

-- temporary adding rtp integration data to fact_payroll_cycles model because need to add the metric to merge looker table using fact_payroll_cycle
-- the merge table will be deprecated on looker side together with this CTE and logic moved to proper models
real_time_payroll_integrations as (
    select
        legal_entity_id,
        rtp_integration_created_at
    from {{ ref('int_rtp_integration') }}
),

/* UNION ALL to join logic that apply to results before 2025-07-01 with logic valid from 2025-07-01 */
payslip_retrieval_deel_local as (
    select
        payroll_event_external_id,
        boolor_agg(vendor = 'PAYSPACE') as has_payslip_retrieval_dl
    from {{ ref('int_payroll_package_enriched') }}
    where
        deleted_at is null
        and package_type in ('GPPayslips', 'payslips')
        and has_payroll_vendor_integration
        and vendor = 'PAYSPACE'
        and date_trunc(month, work_cycle_start_date) < '2025-07-01'
    group by all

    union all

    select distinct
        payroll_event_id as payroll_event_external_id,
        true as has_payslip_retrieval_dl
    from {{ ref('stg_deel_payroll_data_sync_hub__payslip_package_retrieval_tasks') }}
    where
        status = 'RETRIEVAL_COMPLETED'
        and vendor = 'PAYSPACE'
        and date_trunc(month, cycle_start_date) >= '2025-07-01'
),

invoices as (
    select
        finput.idempotency_key as payroll_event_id,
        pe.payroll_event_type,
        inp.invoice_id as invoice_oid,
        inv.invoice_id,
        inv.status as invoice_status
    from
        {{ ref('stg_deel_billing__fee_billing_inputs') }} as finput
        -- idempotency_key is the payroll event id when the billing input is for GP regular cycle
        left join int_payroll_events as pe on finput.idempotency_key = pe.payroll_event_id
        left join {{ ref('stg_deel_public__gp_invoice_inputs') }} as inp on pe.payroll_event_id = inp.payroll_event_id
        -- invoice's sequence id is the fee billing invoice id in the billing input
        left join {{ ref('stg_deel_billing__fee_billing_invoices') }} as fbi on finput.fee_billing_invoice_id = fbi.sequence_id
        left join {{ ref('looker_dim_invoices') }} as inv
            on inp.invoice_id = inv.invoice_oid
    where
        -- Only looking at regular cycle fee and funding statement fee for GP
        finput.input_type in ('GP_REGULAR_CYCLE', 'GP_OFF_CYCLE')
),

dim_child_invoices as (
    select distinct
        invoice_id,
        issued_at::date as issued_date,
        paid_at::date as paid_date
    from
        {{ ref('dim_child_invoices') }}
),

salary_payout_package as (
    select
        payroll_event_id,
        min(updated_at::date) as updated_date
    from
        {{ ref('fact_payout_packages') }}
    where
        payout_type in ('GP_SALARY', 'EOR_SALARY')
        and deleted_at is null
        and status = 'COMPLETED'
    group by all
),

auto_cycles as (
    select entity_id as payroll_event_id
    from {{ ref('stg_deel_payroll_management_metadata') }}
    where key = 'isAutomated'
),

pms_cycle_actual_states as (
    select
        cycle_id,
        state
    from {{ ref('int_pms_cycle_state_transitions') }}
    where is_last_state_change
),

final as (
    select
        -- IDs
        pe.payroll_event_id,
        pe.payroll_settings_id,
        pe.payroll_schedule_id,
        pe.payroll_legal_entity_id,
        le.organization_id,
        pe.icp_id,
        calendar.payroll_calendar_id,
        pe.global_ledger_log_id,
        ca.last_status_changed_by_id,
        funding.funding_invoice_id,
        iv.invoice_oid,
        iv.invoice_id,

        -- Strings
        pe.gl_report_id_list,
        pe.payroll_cycle_reference,
        pe.payroll_payment_method,
        pe.cycle_state,
        pe.cycle_action_state,
        pmsc.state as pms_state,
        pe.cycle_type,
        pe.experience_type,
        pe.payroll_event_type,
        pe.payroll_cycle_prm,
        pe.payroll_cycle_pim,
        gll.type as gl_log_type,
        calendar_comparison.payroll_submission_status,
        calendar_comparison.payroll_publishing_status,
        calendar_comparison.payroll_approval_status,
        calendar_comparison.payslip_publishing_status,
        calendar_comparison.payment_receipt_status,
        pe.payroll_legal_entity_country_code,
        prms.prm_list,
        prms.prm_backup_list,
        pe.vendor,
        ca.last_cycle_status_action,
        funding.funding_status,
        pe.fx_destination_currency,
        pe.fx_source_currency,
        icp.name as icp_name,

        -- Numerics
        calendar_comparison.payroll_submission_datediff,
        calendar_comparison.payroll_publishing_datediff,
        calendar_comparison.payroll_approval_datediff,
        calendar_comparison.payslip_published_datediff,
        calendar_comparison.payment_receipt_datediff,
        calendar_comparison.days_till_expected_payroll_submission,
        calendar_comparison.days_till_expected_payroll_publishing,
        calendar_comparison.days_till_expected_payroll_approval,
        calendar_comparison.days_till_expected_payslip_published,
        calendar_comparison.days_till_expected_payment_receipt_date,
        calendar_comparison.hours_between_submitted_to_prm_uploaded,
        calendar_comparison.hours_between_prm_uploaded_to_published,
        calendar_comparison.hours_between_published_to_approved,
        g2n.employer_cost,
        g2n.liabilities,
        g2n.net_salaries,
        g2n.g2n_total_employees,
        g2n.g2n_contracts_discrepancies,
        crc.count_client_report_contracts,
        items.employments_w_recurring_items,
        items.total_recurring_items,
        items.recurring_items_amount,
        pe.payroll_current_version,
        zpt.count_total_tickets,
        zpt.count_payslip_tickets,
        zpt.count_payroll_calcs_tickets,
        zpt.count_payroll_invoices_tickets,
        zpt.count_payroll_adjustments_tickets,
        zpt.count_payroll_payouts_tickets,
        funding.funding_amount,
        data_contracts_changed.count_data_changes_in_contracts,
        employee_status.count_starter_contracts,
        employee_status.count_leaver_contracts,
        pre_submission_documents.count_pre_submission_documents,
        expenses.count_contracts_with_expense,
        pe.fx_rate,
        datediff(day, pfi.issued_date, pfi.paid_date) as days_funding_invoice_issued_to_paid,
        datediff(day, pfi.paid_date, funding.funding_updated_at::date) as days_funding_invoice_paid_to_money_received,
        datediff(day, funding.funding_updated_at::date, spp.updated_date) as days_money_received_to_employee_paid,

        -- Booleans
        pe.has_gl_generation_error, --flag with accurate information from 16th Feb, the date when the database in the backend was created
        pe.is_payroll_entity_setting_active,
        pe.has_embedded_payroll_enabled,
        pe.is_created_by_admin,
        coalesce(calendar.is_liability_payment_uploaded, false) as is_liability_payment_uploaded,
        coalesce(calendar.is_deel_liabilities_report_uploaded, false) as is_deel_liabilities_report_uploaded,
        coalesce(calendar.is_salary_payment_uploaded, false) as is_salary_payment_uploaded,
        coalesce(calendar.is_gl_report_uploaded, false) as is_gl_report_uploaded,
        coalesce(calendar.is_gpgl_report_uploaded, false) as is_gpgl_report_uploaded,
        coalesce(calendar.is_liabilities_report_uploaded, false) as is_liabilities_report_uploaded,
        coalesce(calendar.is_g2n_report_uploaded, false) as is_g2n_report_uploaded,
        pe.is_soft_gp_enabled,
        calendar.is_first_parallel_cycle,
        calendar.is_first_regular_cycle,
        scheduled_publish.is_active as has_active_autopublish_setting,
        coalesce(scheduled_publish.published_at is not null, true) as is_auto_published,
        iff(
            calendar_comparison.payroll_submission_status = 'due_today'
            or calendar_comparison.payroll_publishing_status = 'due_today'
            or calendar_comparison.payroll_approval_status = 'due_today'
            or calendar_comparison.payslip_publishing_status = 'due_today',
            true,
            false
        ) as has_payroll_milestone_due_today,
        iff(
            calendar_comparison.payroll_submission_status = 'overdue'
            or calendar_comparison.payroll_publishing_status = 'overdue'
            or calendar_comparison.payroll_approval_status = 'overdue'
            or calendar_comparison.payslip_publishing_status = 'overdue',
            true,
            false
        ) as has_payroll_milestone_overdue,
        iff(calendar_comparison.payment_receipt_status = 'due_today', true, false) as has_payment_milestone_due_today,
        iff(calendar_comparison.payment_receipt_status = 'overdue', true, false) as has_payment_milestone_overdue,
        iff(calendar_comparison.payroll_approval_status = 'overdue', true, false) as has_approval_milestone_overdue,
        iff(calendar_comparison.payroll_submission_status = 'overdue', true, false) as has_submission_milestone_overdue,
        iff(has_payroll_milestone_due_today = true or has_payment_milestone_due_today = true, true, false) as has_milestone_due_today,
        iff(has_payroll_milestone_overdue = true or has_payment_milestone_overdue = true, true, false) as has_milestone_overdue,
        coalesce(date_trunc(day, pe.payroll_setting_deactivated_at) <= pe.cycle_start_date, false) as is_cycle_post_deactivation,
        pe.has_payroll_vendor_integration,
        coalesce(ca.is_active = false, false) as is_pcc_cycle_deactivated,
        iff(crc.count_client_report_contracts is not null, true, false) as has_client_payroll_report,
        iff(items.employments_w_recurring_items is not null, true, false) as has_recurring_payroll_items_report,
        iff(data_contracts_changed.payroll_event_id is not null, true, false) as has_contracts_data_changes,
        iff(employee_status.count_starter_contracts > 0, true, false) as has_starter_contracts,
        iff(employee_status.count_leaver_contracts > 0, true, false) as has_leaver_contracts,
        iff(pre_submission_documents.payroll_event_external_id is not null, true, false) as has_pre_submission_documents,
        iff(expenses.payroll_event_id is not null, true, false) as has_expenses,
        iff(payroll_packages.has_time_off_report = 1, true, false) as has_time_off_report,
        iff(payroll_packages.has_pension_report = 1, true, false) as has_pension_report,
        iff(payroll_packages.has_timesheet_report = 1, true, false) as has_timesheet_report,
        cc.is_missing_payroll_calendar,
        cc.is_payroll_calendar_wrong_order,
        cc.has_calendar_date_above_threshold,
        cc.has_calendar_date_before_start_date,
        cc.has_payroll_calendar_issue,
        frac.payroll_event_id is not null as is_first_regular_cycle_approved,
        rtp.legal_entity_id is not null as has_rtp_enabled, -- temporary entity level field added due to looker merge table. To be removed in the next 2 weeks
        coalesce(payslip_dl.has_payslip_retrieval_dl, false) as has_payslip_retrieval_dl,
        pe.is_eligible_for_pts_report,
        pe.is_rtp_automated,
        pe.is_entity_country_deel_enabled,
        pe.has_deel_local_enabled,
        ac.payroll_event_id is not null as is_offcycle_automated,
        coalesce(dim_pcc.is_cycle_active, true) as is_cycle_active, --feature implemented in PCC; some cycles don't have a record since PRM should tag the cycle

        -- Dates
        pe.cycle_start_date,
        pe.cycle_end_date,
        calendar.expected_payroll_submission_date,
        calendar.expected_payroll_publishing_date,
        calendar.expected_payroll_approval_date,
        calendar.expected_payroll_funding_date,
        calendar.expected_payment_receipt_date,
        calendar.expected_payslips_published_date,
        calendar.expected_pay_date,
        calendar.calendar_cycle_start_date,
        pe.fx_conversion_date,
        pfi.issued_date as funding_invoice_issued_date,
        pfi.paid_date as funding_invoice_paid_date,
        funding.funding_updated_at::date as funding_money_received_date,
        spp.updated_date as employee_paid_date,

        -- Timestamps
        pe.payroll_event_created_at,
        pe.cycle_lock_at,
        calendar.first_payroll_submitted_at,
        calendar.last_payroll_submitted_at,
        calendar.first_payroll_prm_uploaded_at,
        calendar.last_payroll_prm_uploaded_at,
        calendar.first_payroll_published_at,
        calendar.last_payroll_published_at,
        calendar.first_payroll_approved_at,
        calendar.last_payroll_approved_at,
        calendar.first_payroll_mark_paid_at,
        calendar.last_payroll_mark_paid_at,
        calendar.first_payroll_mark_completed_at,
        calendar.last_payroll_mark_completed_at,
        calendar.first_payroll_reverted_at,
        calendar.last_payroll_reverted_at,
        calendar.first_payroll_rejected_at,
        calendar.last_payroll_rejected_at,
        calendar.calendar_updated_at,
        calendar.first_payslip_published_at,
        coalesce(calendar.last_payslip_published_at, scheduled_publish.published_at) as last_payslip_published_at,
        calendar.payment_receipt_date,
        funding.funding_created_at,
        funding.funding_payment_completed_at,
        scheduled_publish.published_at as auto_published_at,
        scheduled_publish.created_at as auto_publish_created_at,
        scheduled_publish.expected_auto_published_date,
        g2n.g2n_created_at,
        g2n.g2n_updated_at,
        g2nv.first_g2n_variance_created_at,
        g2nv.first_g2n_variance_explained_at,
        pe.payroll_setting_deactivated_at,
        g.first_icp_g2n_uploaded_at,
        g.last_icp_g2n_uploaded_at,
        pe.vendor_entity_created_at,
        ca.last_status_changed_at,
        rtp.rtp_integration_created_at

    from int_payroll_events as pe
        left join calendar
            on pe.payroll_event_id = calendar.payroll_event_id
        left join calendar_comparison
            on pe.payroll_event_id = calendar_comparison.payroll_event_id
        left join gross_to_net as g2n
            on pe.payroll_event_id = g2n.payroll_event_external_id
        left join recurring_items as items
            on pe.payroll_event_id = items.payroll_event_id
        left join scheduled_publish
            on pe.payroll_event_id = scheduled_publish.payroll_event_id
        left join client_report_contracts as crc
            on pe.payroll_event_id = crc.payroll_event_id
        left join gl_log as gll
            on pe.global_ledger_log_id = gll.global_ledger_log_id
        left join legal_entity as le
            on pe.payroll_legal_entity_id = le.legal_entity_id
        left join first_g2n_variance as g2nv
            on pe.payroll_event_id = g2nv.payroll_event_id
        left join prms
            on
                pe.payroll_legal_entity_country_code = prms.country_code
                and date_trunc(month, pe.cycle_start_date) = prms.date_month
        left join zendesk_payroll_tickets as zpt
            on
                date_trunc(month, pe.cycle_start_date) = zpt.month
                and pe.payroll_legal_entity_country_code = zpt.country
        left join last_icp_g2n as g
            on pe.payroll_event_id = g.payroll_event_external_id
        left join last_cycle_activity as ca
            on pe.payroll_event_id = ca.payroll_event_id
        left join funding
            on pe.payroll_event_id = funding.payroll_event_external_id
        left join data_contracts_changed
            on pe.payroll_event_id = data_contracts_changed.payroll_event_id
        left join employee_status
            on pe.payroll_event_id = employee_status.payroll_event_id
        left join pre_submission_documents
            on pe.payroll_event_id = pre_submission_documents.payroll_event_external_id
        left join expenses
            on pe.payroll_event_id = expenses.payroll_event_id
        left join payroll_packages
            on pe.payroll_event_id = payroll_packages.payroll_event_external_id
        left join unioned_calendar_checks as cc
            on pe.payroll_event_id = cc.payroll_event_id
        left join first_regular_approval_cycles as frac
            on pe.payroll_event_id = frac.payroll_event_id
        left join real_time_payroll_integrations as rtp
            on pe.payroll_legal_entity_id = rtp.legal_entity_id
        left join invoices as iv
            on pe.payroll_event_id = iv.payroll_event_id
        left join dim_child_invoices as pfi
            on funding.funding_invoice_id = pfi.invoice_id
        left join salary_payout_package as spp
            on pe.payroll_event_id = spp.payroll_event_id
        left join payslip_retrieval_deel_local as payslip_dl
            on pe.payroll_event_id = payslip_dl.payroll_event_external_id
        left join icp
            on pe.icp_id = icp.icp_id
        left join auto_cycles as ac
            on pe.payroll_event_id = ac.payroll_event_id
        left join pms_cycle_actual_states as pmsc
            on pe.payroll_event_id = pmsc.cycle_id
        left join pcc_cycle_dimensions as dim_pcc
            on pe.payroll_event_id = dim_pcc.cycle_id
)

select *

from final
