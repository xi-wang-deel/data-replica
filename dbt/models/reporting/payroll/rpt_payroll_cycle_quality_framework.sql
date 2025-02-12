-- rpt_payroll_cycle_quality_framework.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['bi_daily']
) }}

with payslips_on_time as (
    select
        payroll_event_external_id,
        count_if(payslip_published_at::date <= expected_payslips_published_date::date) as count_payslips_published_on_time
    from {{ ref('fact_payslips') }}
    where payslip_published_at is not null
    group by payroll_event_external_id
),

payslip_by_emp as (
    select
        e.payroll_event_id,
        e.payroll_legal_entity_id,
        e.cycle_start_date,
        e.cycle_end_date,
        e.contract_oid,
        e.employment_id,
        p.expected_payslips_published_date,
        min(p.payslip_created_at) as first_payslip_created_at,
        max(p.payslip_created_at) as last_payslip_created_at,
        min(p.payslip_published_at) as first_payslip_published_at,
        max(p.payslip_published_at) as last_payslip_published_at


    from {{ ref('fact_employee_payroll_cycles') }} as e
        left join {{ ref('fact_payslips') }} as p
            on
                e.payroll_event_id = p.payroll_event_external_id
                and e.contract_oid = p.contract_oid
    group by
        e.payroll_event_id,
        e.payroll_legal_entity_id,
        e.cycle_start_date,
        e.cycle_end_date,
        e.contract_oid,
        e.employment_id,
        p.expected_payslips_published_date
),

agg_payslips as (
    select
        payroll_event_id,
        cycle_start_date,
        cycle_end_date,
        count(distinct contract_oid) as total_contracts_in_cycle,
        count(distinct case when first_payslip_created_at is null then contract_oid end) as contracts_no_payslips_created,
        count(distinct case when first_payslip_published_at is null then contract_oid end) as contracts_no_payslips_published,
        count(distinct case when last_payslip_published_at::date > expected_payslips_published_date then contract_oid end)
            as contracts_late_published_payslip,
        count(distinct case when last_payslip_created_at::date > expected_payslips_published_date then contract_oid end)
            as contracts_reissued_ps_after_deadline

    from payslip_by_emp
    group by
        payroll_event_id,
        cycle_start_date,
        cycle_end_date
),

payroll_cycles as (
    select
        pc.payroll_event_id,
        pc.payroll_cycle_reference,
        pc.payroll_legal_entity_id,
        le.country_code,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.g2n_total_employees,
        pc.last_payroll_submitted_at,
        pc.last_payroll_approved_at,
        pc.expected_pay_date,
        count(distinct payslips.payslip_id) as count_payslips,
        count(distinct case when payslips.payslip_published_at is not null then payslips.payslip_id end) as count_payslips_published,
        sum(
            iff(payslips.payslip_deleted_at is not null and payslips.payslip_published_at is not null, 1, 0)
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
    where pc.g2n_total_employees > 0 and pc.net_salaries > 0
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
        left join {{ ref('stg_seeds_countries') }} as d
            on t.employee_country = d.zendesk_employee_country
    where
        t.domain_product_team_mapping in ('Payroll', 'Global Payroll')
        and t.custom_domain in ('Payroll Payslips', 'Payroll Calculations', 'Payroll Invoices', 'Payroll Payouts', 'Payroll Adjustments')
    group by date_trunc(month, t.created_at), d.alpha_2
),

-- count of payslips by cycle start month and country code
payslips_by_cycle_month as (
    select
        date_trunc(month, fp.cycle_start_date) as cycle_month,
        c.contract_country as country,
        count(distinct fp.payslip_id) as count_payslips
    from
        {{ ref('fact_payslips') }} as fp
        left join {{ ref('int_contracts') }} as c
            on fp.contract_oid = c.contract_oid
    where fp.payslip_published_at is not null
    group by date_trunc(month, fp.cycle_start_date), c.contract_country
),

g2n_by_cycle as (
    select
        g.payroll_event_external_id as payroll_event_id,
        count(distinct g.g2n_report_id) as count_g2n,
        count(distinct case when g.has_blocking_errors = true then g.g2n_report_id end) as count_block_errors_g2n,
        count(distinct case when g.g2n_deleted_at is not null then g.g2n_report_id end) as count_deleted_g2n,
        count(distinct case when g.g2n_created_at > p.first_payroll_published_at then g.g2n_report_id end) as count_g2n_after_payroll_published
    from {{ ref('int_g2n_reports') }} as g
        left join {{ ref('fact_payroll_cycles') }} as p
            on g.payroll_event_external_id = p.payroll_event_id
    group by g.payroll_event_external_id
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
        count(distinct case when rc.root_cause is not null then psm.payroll_support_request_message_id end)
            as error_pcc_messages_per_cycle,
        count_pcc_messages_per_cycle / count(distinct psm.affected_employee_contract_id) as count_messages_per_contract_per_cycle
    from
        {{ ref('payroll_support_messages') }} as psm
        left join {{ ref('zendesk_support_deel__tickets') }} as z
            on psm.zendesk_ticket_id = z.ticket_id
        left join {{ ref('payroll_quality_root_causes') }} as rc
            on z.custom_root_cause_support = rc.root_cause
    where
        psm.payroll_step in ('PAYROLL_PACKAGE', 'PAYROLL_SUBMISSION')
        and psm.affected_employee_contract_id is not null
    group by psm.payroll_event_id
),

-- Adjusted Payroll Report Item logic - CTE 1
count_items_changed as ( -- count of payroll items that were changed
    select
        employment_payroll_event_id,
        max(updated_at) as last_updated_at,
        count(distinct payroll_report_item_id) as count_updated_items
    from {{ ref('stg_deel_employment__payroll_report_items') }}
    where last_change_by is not null
    group by employment_payroll_event_id
),

-- Adjusted Payroll Report Item logic - CTE 2
items_by_payroll_event as ( -- getting number of updated items per contract id and payroll event id
    select
        pri.value as contract_oid,
        epe.payroll_event_id,
        max(count_items_changed.last_updated_at) as last_updated_at,
        sum(count_items_changed.count_updated_items) as items_adjusted_on_payslip
    from
        {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
        left join {{ ref('stg_deel_employment__payroll_report_items') }} as pri
            on epe.employment_payroll_event_id = pri.employment_payroll_event_id
        left join {{ ref('stg_deel_employment__payroll_report_columns') }} as prc
            on pri.payroll_report_column_id = prc.payroll_report_column_id
        left join count_items_changed
            on epe.employment_payroll_event_id = count_items_changed.employment_payroll_event_id
    where prc.system_name = 'CONTRACT_OID'
    group by pri.value, epe.payroll_event_id
),

-- Adjusted Payroll Report Item logic - CTE 3
adjustments_per_payslip as (
    select
        i.payroll_event_id,
        sum(case
            when coalesce(i.last_updated_at > fp.expected_payslips_published_date, false) = true then 1
            else 0
        end) as count_payslips_with_items_adjusted_after_publishing_date,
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
    group by i.payroll_event_id
),

-- Corrected Payroll Packages
corrected_payslip_packages as (
    select
        p.payroll_event_external_id,
        count(distinct p.payroll_package_id) as total_payroll_packages,
        count(distinct case when p.rejecter_id is not null then p.payroll_package_id end) as count_rejected_payslips_by_prm,
        sum(case when p.is_correction = 'true' then 1 else 0 end) as count_corrected_payroll_packages,
        count(distinct case when p.package_type in ('payslips', 'GPPayslips') then p.payroll_package_id end) as count_payslip_packages,
        sum(case when p.package_type in ('payslips', 'GPPayslips') and p.is_correction = 'true' then 1 else 0 end)
            as count_corrected_payslip_packages,
        count(distinct case when date_trunc(day, p.published_at) > c.expected_payroll_publishing_date then p.payroll_package_id end)
            as count_late_payroll_packages
    from
        {{ ref('stg_deel_public__payroll_packages') }} as p
        left join {{ ref('int_payroll_calendar_steps_mapped') }} as c
            on p.payroll_event_external_id = c.payroll_event_id
    where p.payroll_event_external_id is not null
    group by p.payroll_event_external_id
),

-- Payroll Rejection Metrics 
payroll_rejected_events as (
    select
        e.payroll_event_id,
        e.version,
        e.status,
        e.rejected_by,
        e.rejected_at,
        p.name,
        p.email,
        ide.job_title,
        coalesce(p.email ilike '%deel.com%', false) as was_rejected_by_deel
    from {{ ref('stg_deel_employment__payroll_event_versions') }} as e
        left join {{ ref('stg_deel_public__profile') }} as p
            on e.rejected_by = p.user_id
        left join {{ ref('int_deel_employees') }} as ide
            on p.profile_id = ide.deel_profile_id
    where e.status = 'REJECTED'
),

rejection_metrics as (
    select
        payroll_event_id,
        count(distinct version) as count_rejection,
        count(distinct case when was_rejected_by_deel = false then version end) as count_rejected_by_client,
        max(rejected_at) as last_rejected_at,
        listagg(distinct name, ', ') as rejected_by_name,
        listagg(distinct job_title, ', ') as rejected_by_job_title
    from payroll_rejected_events
    group by payroll_event_id
),

-- Interim Payment Metrics
payout_packages as (
    select
        pr.payroll_event_id,
        max(pr.max_arrival_time) as payment_due_date,
        min(pr.request_created_at) as min_request_created_at,
        max(pr.request_created_at) as max_request_created_at,
        min(pr.request_completed_at) as min_request_completed_at,
        max(pr.request_completed_at) as max_request_completed_at
    from {{ ref('fact_payment_requests') }} as pr
    group by pr.payroll_event_id
),

fact_pp as (
    select
        payroll_event_id,
        count(distinct case when date_trunc(day, created_at) <= due_date then payout_package_id end) as count_payout_packages_generated_ontime,
        count(distinct payout_package_id) as count_total_payout_packages

    from {{ ref('fact_payout_packages') }}
    group by payroll_event_id
),

liabilities as (
    select
        pp.payroll_event_external_id as payroll_event_id,
        pp.upload_status as liability_upload_status,
        pp.created_at as liability_created_at,
        pp.uploaded_at as liability_uploaded_at,
        row_number() over (partition by pp.payroll_event_external_id order by pp.created_at desc nulls last) as rn
    from {{ ref('payroll_packages') }} as pp
    where pp.package_type in ('liabilities', 'liabilityPayments')
),

-- Payroll Quality Metrics
quality as (
    select
        -- Payroll Cycle Dimensions
        pc.payroll_event_id,
        pc.payroll_legal_entity_id,
        pc.payroll_cycle_reference,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.last_payroll_submitted_at,
        pc.last_payroll_approved_at,
        pc.g2n_total_employees,

        -- Payslip Metrics
        pc.count_payslips,
        coalesce(pc.count_payslips_published_on_time, 0) as count_payslips_published_on_time,
        coalesce(pc.count_payslips_deleted_after_publishing, 0) as count_payslips_deleted_after_publishing,

        -- Payroll Package Metrics
        g2n.count_g2n,
        g2n.count_block_errors_g2n,
        g2n.count_deleted_g2n,
        g2n.count_g2n_after_payroll_published,
        cpp.count_payslip_packages,
        cpp.count_corrected_payslip_packages,
        cpp.total_payroll_packages,
        cpp.count_late_payroll_packages,
        cpp.count_rejected_payslips_by_prm,
        cpp.count_corrected_payroll_packages,
        coalesce(fpp.count_total_payout_packages, 0) as count_total_payout_packages,
        coalesce(fpp.count_payout_packages_generated_ontime, 0) as count_payout_packages_generated_ontime,

        -- Adjustment Metrics
        coalesce(adj.count_payslips_with_items_adjusted_after_publishing_date, 0) as count_payslips_with_items_adjusted_after_publishing_date,
        coalesce(adj.count_items_adjusted_on_payslip, 0) as count_items_adjusted_on_payslip,

        -- Payroll Rejection Metrics
        coalesce(rm.last_rejected_at is not null, false) as was_rejected,
        coalesce(rm.count_rejected_by_client > 0, false) as was_rejected_by_client,
        rm.count_rejection,
        rm.rejected_by_name,
        rm.rejected_by_job_title,

        -- Interim Employees Payment Metrics
        coalesce(pp.min_request_created_at, l.liability_created_at) as payment_date_1,
        coalesce(pp.min_request_completed_at, l.liability_uploaded_at) as payment_date_2,
        pc.expected_pay_date,
        coalesce(pc.expected_pay_date is not null, false) as has_payment_calendar,
        case
            when pc.expected_pay_date is null then 'missing_calendar'
            when coalesce(pp.min_request_created_at, l.liability_created_at) is null then 'missing_payment_timestamp'
            when
                date_trunc(day, coalesce(pp.min_request_created_at, l.liability_created_at)) <= date_trunc(day, pc.expected_pay_date)
                then 'paid_on_time'
            else 'paid_late'
        end
            as payment_status,

        -- PCC Metrics
        coalesce(pcc.count_pcc_messages_per_cycle, 0) as count_pcc_messages_per_cycle,
        coalesce(pcc.count_messages_per_contract_per_cycle, 0) as count_messages_per_contract_per_cycle,

        -- Zendesk Ticket Metrics
        coalesce(zd_tickets.tickets_per_payslip, 0) as avg_tickets_per_payslip,

        -- Custom Booleans for Summary Metrics
        coalesce(pc.count_payslips_published = pc.count_payslips_published_on_time, false) as was_cycle_ontime,
        coalesce(
            coalesce(pc.count_payslips_deleted_after_publishing, 0) = 0
            and coalesce(adj.count_payslips_with_items_adjusted_after_publishing_date, 0) = 0
            and coalesce(rm.count_rejected_by_client > 0, false) = false,
            false
        ) as was_cycle_accurate,
        coalesce(g2n.count_g2n = 1, false) as is_single_g2n_upload,
        coalesce(g2n.count_g2n_after_payroll_published > 0, false) as has_g2n_generated_after_payroll_published,
        coalesce(pcc.error_pcc_messages_per_cycle > 0, false) as has_customer_contact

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
        left join g2n_by_cycle as g2n
            on pc.payroll_event_id = g2n.payroll_event_id
        left join rejection_metrics as rm
            on pc.payroll_event_id = rm.payroll_event_id
        left join payout_packages as pp
            on pc.payroll_event_id = pp.payroll_event_id
        left join liabilities as l
            on
                pc.payroll_event_id = l.payroll_event_id
                and l.rn = 1
        left join fact_pp as fpp
            on pc.payroll_event_id = fpp.payroll_event_id

),

-- Payroll Cycle Processing Status
pc_status as (
    select
        payroll_event_id,
        cycle_start_date,
        cycle_end_date,
        case
            when first_payroll_submitted_at is not null then payroll_submission_status
            when first_payroll_submitted_at is null then 'not submitted'
        end as status,
        '1.submitted' as stage,
        first_payroll_submitted_at as timestamp
    from {{ ref('fact_payroll_cycles') }}
    union all
    select
        payroll_event_id,
        cycle_start_date,
        cycle_end_date,
        case
            when first_payroll_prm_uploaded_at is not null then payroll_publishing_status
            when first_payroll_prm_uploaded_at is null then 'not uploaded'
        end as status,
        '2.prm uploaded' as stage,
        first_payroll_prm_uploaded_at as timestamp
    from {{ ref('fact_payroll_cycles') }}
    union all
    select
        payroll_event_id,
        cycle_start_date,
        cycle_end_date,
        case
            when first_payroll_published_at is not null then payroll_publishing_status
            when first_payroll_published_at is null then 'not published'
        end as status,
        '3.published' as stage,
        first_payroll_published_at as timestamp
    from {{ ref('fact_payroll_cycles') }}
    union all
    select
        payroll_event_id,
        cycle_start_date,
        cycle_end_date,
        case
            when first_payroll_approved_at is not null then payroll_approval_status
            when first_payroll_approved_at is null then 'not approved'
        end as status,
        '4.approved' as stage,
        first_payroll_approved_at as timestamp
    from {{ ref('fact_payroll_cycles') }}
),

payroll_process_status as (
    select
        q.was_cycle_ontime,
        q.was_cycle_accurate,
        q.has_customer_contact,
        q.count_payslips_with_items_adjusted_after_publishing_date,
        q.count_payslips_deleted_after_publishing,
        q.count_pcc_messages_per_cycle,
        q.count_payslips,
        q.count_payslips_published_on_time,
        p.*,
        row_number() over (partition by p.payroll_event_id order by p.timestamp asc, p.stage asc) as rank_status
    from quality as q
        left join pc_status as p
            on q.payroll_event_id = p.payroll_event_id
    where p.status not in ('early', 'on_time', 'due_later')
),

payroll_process_concat as (
    select
        payroll_event_id,
        max(case when stage = '1.submitted' then (concat(stage, ':', status)) end) as status_1st,
        max(case when stage = '2.prm uploaded' then (concat(stage, ':', status)) end) as status_2nd,
        max(case when stage = '3.published' then (concat(stage, ':', status)) end) as status_3rd,
        max(case when stage = '4.approved' then (concat(stage, ':', status)) end) as status_4th
    from payroll_process_status
    group by payroll_event_id
),

-- Payroll Accuracy Status
accuracy_status as (
    select
        payroll_event_id,
        cycle_start_date,
        cycle_end_date,
        case
            when was_rejected_by_client = true then 'client_rejected'
            when
                count_payslips_with_items_adjusted_after_publishing_date > 0 and count_payslips_deleted_after_publishing > 0
                then 'items_adjusted_and_payslips_deleted'
            when count_payslips_with_items_adjusted_after_publishing_date > 0 and count_payslips_deleted_after_publishing = 0 then 'items_adjusted'
            when count_payslips_with_items_adjusted_after_publishing_date = 0 and count_payslips_deleted_after_publishing > 0 then 'payslips_deleted'
            when count_payslips_with_items_adjusted_after_publishing_date = 0 and count_payslips_deleted_after_publishing = 0 then 'N/A'
        end as accuracy_status
    from quality
),

g2n_status as (
    select
        payroll_event_id,
        cycle_start_date,
        cycle_end_date,
        case
            when coalesce(count_g2n, 0) = 0 then 'no g2n uploaded'
            when coalesce(count_g2n_after_payroll_published, 0) > 0 then 'g2n generated after payroll published'
        end as g2n_status
    from quality
),

-- Payroll Support Message Status
pcc_status as (
    select
        pcc.*,
        z.custom_domain,
        z.custom_root_cause_support as last_chat_load_root_cause,
        row_number() over (partition by pcc.payroll_event_id order by pcc.request_created_at desc) as rank_pcc
    from {{ ref('payroll_support_messages') }} as pcc
        left join {{ ref('zendesk_support_deel__tickets') }} as z
            on pcc.zendesk_ticket_id = z.ticket_id
),

last_pcc as (
    select
        payroll_event_id,
        zendesk_ticket_id,
        concat('PCC:', custom_domain) as custom_domain,
        last_chat_load_root_cause
    from pcc_status
    where rank_pcc = 1
),

pcc_error as (
    select
        pcc.*,
        z.custom_domain,
        z.custom_root_cause_support as last_chat_load_root_cause,
        row_number() over (partition by pcc.payroll_event_id order by pcc.request_created_at desc) as rank_pcc
    from {{ ref('payroll_support_messages') }} as pcc
        left join {{ ref('zendesk_support_deel__tickets') }} as z
            on pcc.zendesk_ticket_id = z.ticket_id
        inner join {{ ref('payroll_quality_root_causes') }} as rc
            on z.custom_root_cause_support = rc.root_cause
),

last_pcc_error as (
    select
        payroll_event_id,
        zendesk_ticket_id,
        concat('PCC:', custom_domain) as custom_domain,
        last_chat_load_root_cause
    from pcc_error
    where rank_pcc = 1
),

qa_flags as (
    select
        payroll_event_id,
        listagg(distinct qa_type, ', ') within group (order by qa_type) as qa_type,
        listagg(distinct flag_type, ', ') within group (order by flag_type) as flag_type,
        count(distinct flag_id) as count_qa_flag,
        count(distinct case when flag_status = 'pending' then flag_id end) as count_pending_flags
    from {{ ref('payroll_qa_flags') }}
    group by payroll_event_id
),

pcc_prm as (
    select
        payroll_event_id,
        completed_by,
        completed_by_email,
        completed_by_name,
        completed_by_title,
        task_template_id,
        task_completed_at,
        row_number() over (partition by payroll_event_id order by task_completed_at desc) as rank_task
    from {{ ref('fact_pcc_tasks') }}
    where
        task_template_id in (6, 7, 30, 9, 10, 11, 12, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25)
        and completed_by_email ilike '%deel.com%'
),

quality_join as (
    select distinct
        -- IDs
        rpt.payroll_event_id,
        pc.payroll_legal_entity_id,
        -- Payroll cycle data
        e.legal_entity_name,
        rpt.cycle_start_date,
        rpt.cycle_end_date,
        pc.experience_type,
        coalesce(gp.has_embedded_payroll_enabled = true, false) as is_embedded_payroll_cycle,
        -- Payroll cycle quality metrics
       case  --noqa
           when  --noqa
               rpt.was_cycle_ontime = true  --noqa
               and rpt.was_cycle_accurate = true  --noqa
               and rpt.is_single_g2n_upload = true  --noqa
               and rpt.has_customer_contact = false  --noqa
               and rpt.was_rejected = false  --noqa
                and rpt.payment_status = 'paid_on_time'
               then true  --noqa
           else false  --noqa
        end as was_cycle_perfect, --noqa
        case
            when rpt.payment_status = 'paid_late' then 'bad'
            when rpt.payment_status = 'missing_calendar' then 'missing_calendar'
            when rpt.payment_status = 'missing_payment_timestamp' then 'missing_payment_timestamp'
            when
                rpt.was_cycle_ontime = true
                and rpt.was_cycle_accurate = true
                and rpt.has_g2n_generated_after_payroll_published = false
                and rpt.has_customer_contact = false
                and rpt.was_rejected = false
                and rpt.payment_status = 'paid_on_time'
                then 'perfect'
            else 'satisfactory'
        end as cycle_quality,
        -- Interim Payment Metrics
        coalesce(date_trunc(day, rpt.payment_date_1) <= date_trunc(day, rpt.expected_pay_date), false) as was_payment_ontime,
        rpt.payment_status,
        rpt.payment_date_1,
        rpt.expected_pay_date,
        rpt.has_payment_calendar,
        rpt.was_cycle_ontime,
        rpt.was_cycle_accurate,
        rpt.is_single_g2n_upload,
        rpt.has_g2n_generated_after_payroll_published,
        rpt.has_customer_contact,
        rpt.count_g2n,
        rpt.count_block_errors_g2n,
        rpt.count_deleted_g2n,
        rpt.count_g2n_after_payroll_published,
        rpt.count_payslips,
        rpt.count_payslips_published_on_time,
        ap.contracts_no_payslips_created,
        ap.contracts_no_payslips_published,
        ap.total_contracts_in_cycle,
        ap.contracts_late_published_payslip,
        ap.contracts_reissued_ps_after_deadline,
        rpt.total_payroll_packages,
        rpt.count_late_payroll_packages,
        rpt.count_rejected_payslips_by_prm,
        rpt.count_corrected_payroll_packages,
        rpt.count_total_payout_packages,
        rpt.count_payout_packages_generated_ontime,
        rpt.was_rejected,
        rpt.was_rejected_by_client,
        rpt.count_rejection,
        rpt.rejected_by_name,
        rpt.rejected_by_job_title,
        rpt.g2n_total_employees,
        qa.count_qa_flag,
        qa.count_pending_flags,
        datediff(day, e.created_at, rpt.cycle_start_date) as entity_tenure_days,
        datediff(day, pc.first_payroll_submitted_at, pc.first_payslip_published_at) as days_to_process_payroll,
        -- Payroll Cycle Quality Key Drivers
        case
            when rpt.was_cycle_ontime = false then coalesce(concat(p.stage, ':', p.status), '5.late_payslips')
            when rpt.has_g2n_generated_after_payroll_published = true then g2n.g2n_status
            when rpt.was_rejected = true then 'payroll_rejected'
            when rpt.payment_status != 'paid_on_time' then rpt.payment_status
            when rpt.was_cycle_accurate = false then a.accuracy_status
            when rpt.has_customer_contact = true then coalesce(er.custom_domain, 'customer contacted')
            else 'perfect_cycle'
        end as key_driver,
        case
            when
                rpt.was_cycle_ontime = false
                then coalesce(nullif(array_to_string(array_construct_compact(cc.status_1st, cc.status_2nd, cc.status_3rd, cc.status_4th), ','),''),'5.late_payslips') --noqa
        end as ontime_status,
        cc.status_1st as payroll_submitted_status,
        cc.status_2nd as prm_uploaded_status,
        cc.status_3rd as payroll_published_status,
        cc.status_4th as payroll_approval_status,
        case
            when rpt.has_g2n_generated_after_payroll_published = true then g2n.g2n_status
        end as g2n_status,
        case
            when rpt.was_rejected = true then concat(rpt.count_rejection, ' payroll rejection(s)')
        end as rejection_status,
        case
            when rpt.was_cycle_accurate = false then a.accuracy_status
        end as accuracy_status,
        case
            when rpt.has_customer_contact = true then coalesce(er.custom_domain, 'customer contacted')
        end as customer_contact_topic,
        er.last_chat_load_root_cause as contacted_root_cause,
        pcc.last_chat_load_root_cause as contacted_general_inquiry,
        qa.qa_type,
        qa.flag_type

    from quality as rpt
        left join payroll_process_status as p
            on
                rpt.payroll_event_id = p.payroll_event_id
                and p.rank_status = 1
        left join payroll_process_concat as cc
            on rpt.payroll_event_id = cc.payroll_event_id
        left join accuracy_status as a
            on rpt.payroll_event_id = a.payroll_event_id
        left join g2n_status as g2n
            on rpt.payroll_event_id = g2n.payroll_event_id
        left join last_pcc as pcc
            on rpt.payroll_event_id = pcc.payroll_event_id
        left join last_pcc_error as er
            on rpt.payroll_event_id = er.payroll_event_id
        left join qa_flags as qa
            on rpt.payroll_event_id = qa.payroll_event_id
        left join agg_payslips as ap
            on rpt.payroll_event_id = ap.payroll_event_id
        left join {{ ref('fact_payroll_cycles') }} as pc
            on rpt.payroll_event_id = pc.payroll_event_id
        left join {{ ref('dim_payroll_entities') }} as e
            on pc.payroll_legal_entity_id = e.payroll_legal_entity_id
        left join {{ ref('dim_gp_entities') }} as gp
            on pc.payroll_legal_entity_id = gp.payroll_legal_entity_id
    where
        rpt.cycle_start_date between '2023-06-01' and current_date()
        and pc.payroll_event_type = 'REGULAR'
        and pc.experience_type = 'GP'
),

rank_cycle as (
    select
        *,
        row_number() over (partition by payroll_legal_entity_id order by cycle_start_date asc) as cycle_order
    from quality_join
),

final as (
    select
        q.*,
        iff(q.was_cycle_ontime = false, 1, 0)
        + iff(q.was_cycle_accurate = false, 1, 0)
        + iff(q.has_g2n_generated_after_payroll_published = true, 1, 0)
        + iff(q.has_customer_contact = true, 1, 0)
        + iff(q.was_rejected = true, 1, 0)
        + iff(q.was_payment_ontime = false, 1, 0)
            as imperfect_level,
        d.driven_by,
        p.task_template_id,
        p.completed_by_email,
        p.completed_by_name,
        p.completed_by_title,
        coalesce(q.cycle_order >= 3, false) as is_entity_mature,
        coalesce(q.cycle_order = 1, false) as is_first_cycle
    from rank_cycle as q
        left join {{ ref('payroll_quality_drivers_mapping') }} as d
            on q.key_driver = d.key_driver
        left join pcc_prm as p
            on
                q.payroll_event_id = p.payroll_event_id
                and p.rank_task = 1
)

select * from final
