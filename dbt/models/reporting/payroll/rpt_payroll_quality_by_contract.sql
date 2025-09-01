-- rpt_payroll_quality_by_contract.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['bi_daily']
) }}

with g2n_by_cycle as (
    select
        g.payroll_event_external_id as payroll_event_id,
        count(g.g2n_report_id) as count_g2n,
        count(case when g.g2n_deleted_at is not null then g.g2n_report_id end) as count_deleted_g2n,
        count(case when g.g2n_created_at > p.first_payroll_published_at then g.g2n_report_id end) as count_g2n_after_payroll_published
    from {{ ref('int_g2n_reports') }} as g
        left join {{ ref('fact_payroll_cycles') }} as p
            on g.payroll_event_external_id = p.payroll_event_id
    group by g.payroll_event_external_id
),

-- Liabilities metrics 
liability_report as (
    select
        l.payroll_event_id,
        count(distinct l.deel_liability_report_id) as count_liability,
        count(distinct l.payroll_package_id) as count_liability_packages
    from {{ ref('fact_deel_liability_report_items') }} as l
    group by l.payroll_event_id
),

liability_items as (
    select
        deel_liability_report_item_id,
        deel_liability_report_id,
        third_party_id,
        payroll_event_id,
        payroll_package_id,
        payroll_event_version,
        third_party_name,
        third_party_payer,
        liability_report_created_at,
        dense_rank() over (partition by payroll_event_id order by liability_report_created_at asc) as rank_first,
        lag(third_party_payer) over (partition by payroll_event_id, third_party_id order by payroll_event_version asc) as pre_payer,
        reference1,
        lag(reference1) over (partition by payroll_event_id, third_party_id order by payroll_event_version asc) as pre_reference1,
        amount,
        lag(amount) over (partition by payroll_event_id, third_party_id order by payroll_event_version asc) as pre_amount

    from {{ ref('fact_deel_liability_report_items') }}
),

compare_report as (
    select
        *,
        (third_party_payer is distinct from pre_payer) as has_change_payer,
        (reference1 is distinct from pre_reference1) as has_change_reference,
        (amount is distinct from pre_amount) as has_change_amount,
        iff(
            rank_first = 1,
            false,
            (
                (third_party_payer is distinct from pre_payer)
                or (reference1 is distinct from pre_reference1)
                or (amount is distinct from pre_amount)
            )
        ) as has_change_item
    from liability_items
),

count_reports_content_changed as (
    select
        payroll_event_id,
        count(distinct case when has_change_item = true then deel_liability_report_id end) as count_liabilities_content_changed

    from compare_report
    group by payroll_event_id
),

g2n_reports as (
    select
        g2n_report_id,
        client_legal_entity_id,
        payroll_event_external_id as payroll_event_id,
        net_salaries,
        lag(net_salaries) over (partition by payroll_event_external_id order by g2n_created_at asc) as pre_net_salaries,
        liabilities,
        lag(liabilities) over (partition by payroll_event_external_id order by g2n_created_at asc) as pre_liabilities,
        g2n_total_employees,
        lag(g2n_total_employees) over (partition by payroll_event_external_id order by g2n_created_at asc) as pre_g2n_total_employees,
        order_g2n_per_payroll_cycle,
        g2n_created_at,
        row_number() over (partition by payroll_event_external_id order by g2n_created_at asc) as rank_first

    from {{ ref('int_g2n_reports') }}
),

compare_g2n as (
    select
        *,
        (net_salaries is distinct from pre_net_salaries) as g2n_change_salaries,
        (liabilities is distinct from pre_liabilities) as g2n_change_liabilities,
        (g2n_total_employees is distinct from pre_g2n_total_employees) as g2n_change_employees,
        iff(
            rank_first = 1,
            false,
            (net_salaries is distinct from pre_net_salaries)
            or (liabilities is distinct from pre_liabilities)
            or (g2n_total_employees is distinct from pre_g2n_total_employees)
        ) as has_g2n_change
    from g2n_reports
),

count_g2n_content_changed as (
    select
        payroll_event_id,
        count(distinct case when has_g2n_change = true then g2n_report_id end) as count_g2n_content_changed

    from compare_g2n
    group by payroll_event_id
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

items_by_payroll_event as ( -- getting number of updated items per contract id and payroll event id
    select
        pri.value as contract_oid,
        epe.payroll_event_id,
        max(count_items_changed.last_updated_at) as last_updated_at,
        sum(count_items_changed.count_updated_items) as items_adjusted_on_payroll_report
    from
        {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
        left join {{ ref('stg_deel_employment__payroll_report_items') }} as pri
            on epe.employment_payroll_event_id = pri.employment_payroll_event_id
        left join count_items_changed
            on epe.employment_payroll_event_id = count_items_changed.employment_payroll_event_id
    where pri.value is not null
    group by pri.value, epe.payroll_event_id
),

adjustments_per_payslip as (
    select
        i.payroll_event_id,
        i.contract_oid,
        sum(case
            when coalesce(i.last_updated_at > fp.payslip_published_at, false) = true then 1
            else 0
        end) as count_payslips_with_items_adjusted_after_publishing_date,
        sum(i.items_adjusted_on_payroll_report) as count_items_adjusted_on_payroll_report
    from
        {{ ref('fact_payslips') }} as fp
        inner join items_by_payroll_event as i
            on
                fp.contract_oid = i.contract_oid
                and fp.payroll_event_external_id = i.payroll_event_id
    where
        i.last_updated_at is not null
        and coalesce(dateadd(day, 7, i.last_updated_at) > fp.expected_payslips_published_date, false) = true
    group by i.payroll_event_id, i.contract_oid
),

payslip_deleted as (
    select
        ps.payroll_event_external_id as payroll_event_id,
        c.contract_oid,
        count(distinct case when ps.payslip_rejected_at is not null then ps.payroll_package_id end) as count_packages_rejected,
        count(distinct case when ps.payslip_deleted_at is not null and ps.payslip_deleted_at > ps.payslip_published_at then ps.payslip_id end)
            as count_payslips_deleted_after_publishing,
        count(distinct case when date_trunc(day, ps.payslip_created_at) > cal.expected_payslips_published_date then ps.payslip_id end)
            as count_payslips_uploaded_after_publishing_date

    from {{ ref('stg_deel_public__payslips') }} as ps
        left join {{ ref('int_contracts') }} as c
            on coalesce(ps.eor_contract_id, ps.global_payroll_contract_id, ps.peo_contract_id, ps.hris_contract_id) = c.contract_id
        left join {{ ref('int_payroll_calendar_steps_mapped') }} as cal
            on ps.payroll_event_external_id = cal.payroll_event_id
    group by
        ps.payroll_event_external_id,
        c.contract_oid
),

customers_contact as (
    select
        psm.payroll_event_id,
        c.contract_oid,
        count(distinct psm.payroll_support_request_message_id) as error_pcc_messages_per_contract,
        max(case when tfh.field_name = 'status' and tfh.field_value_raw in ('solved', 'closed') then tfh.field_updated_at end)
            as ticket_last_solved_or_closed_at

    from
        {{ ref('payroll_support_messages') }} as psm
        left join {{ ref('zendesk_support_deel__tickets') }} as z
            on psm.zendesk_ticket_id = z.ticket_id
        left join {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }} as tfh
            on z.ticket_id = tfh.ticket_id
        left join {{ ref('int_contracts') }} as c
            on psm.affected_employee_contract_id = c.contract_id
    where
        psm.payroll_step in ('PAYROLL_PAYMENT', 'OTHER_REQUESTS')
        and psm.affected_employee_contract_id is not null
        and z.zd_rc_0 like 'global_payroll%'
        and z.zd_rc_0 not like '%question%'
    group by psm.payroll_event_id, c.contract_oid
),

qa_flag as (
    select
        f.payroll_event_id,
        count(distinct case when f.created_at <= pc.first_payslip_published_at then f.flag_id end) as count_flags_before_published
    from {{ ref('payroll_qa_flags') }} as f
        left join {{ ref('fact_payroll_cycles') }} as pc
            on f.payroll_event_id = pc.payroll_event_id
    group by f.payroll_event_id
),

pcc_tasks as (
    select
        pcc.payroll_event_id,
        pcc.task_template_id,--noqa
        coalesce(pcc.task_template_id = 2 and pcc.task_completed_at <= pc.first_payslip_published_at, false)
            as has_termination_completed_ontime,
        coalesce(pcc.task_template_id = 3 and pcc.task_completed_at <= pc.first_payslip_published_at, false)
            as has_timeoff_completed_ontime,
        coalesce(pcc.task_template_id = 4 and pcc.task_completed_at <= pc.first_payslip_published_at, false)
            as has_datachange_completed_ontime

    from {{ ref('fact_pcc_tasks') }} as pcc
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pcc.payroll_event_id = pc.payroll_event_id
    where pcc.task_template_id in (2, 3, 4)
),

first_submit as (
    select
        payroll_legal_entity_id,
        min(first_payroll_submitted_at) as entity_first_submitted_at
    from {{ ref('fact_payroll_cycles') }}
    group by payroll_legal_entity_id
),

rerun as (
    select
        *,
        case
            when is_change_charged = true then 'Client Driven'
            else 'Deel Driven'
        end as rerun_driver
    from {{ ref('fact_gp_reruns') }}
),

rerun_agg as (
    select
        payroll_event_id,
        count(distinct rerun_driver) as count_drivers,
        count(distinct unique_key) as count_reruns,
        listagg(distinct rerun_driver, ', ') within group (order by rerun_driver) as rerun_driver

    from rerun
    group by payroll_event_id
),

rerun_rank as (
    select
        payroll_event_id,
        rerun_driver,
        count(unique_key) as count_reruns,
        count(unique_key) / sum(count_reruns) over (partition by payroll_event_id) as rerun_pct

    from rerun
    group by
        payroll_event_id,
        rerun_driver
    order by payroll_event_id
),

rerun_driver_flag as (
    select
        payroll_event_id,
        max(case when rerun_pct = 0.5 then 1 else 0 end) as has_tie
    from rerun_rank
    group by payroll_event_id
),

rerun_label as (
    select
        rr.payroll_event_id,
        case
            when rdf.has_tie = 1 then 'Neutral'
            else rr.rerun_driver
        end as cycle_rerun_driver
    from rerun_rank as rr
        inner join rerun_driver_flag as rdf on rr.payroll_event_id = rdf.payroll_event_id
    qualify row_number() over (partition by rr.payroll_event_id order by rr.rerun_pct desc) = 1
),

variances as (
    select
        g2n_report_item_variance_id,
        payroll_event_id,
        g2n_report_item_id,
        contract_id,
        variance_created_at
    from {{ ref('fact_g2n_report_item_variances') }}
    where variance_label = 'Net Pay'
),

va_agg as (
    select
        pp.payroll_event_id,
        pp.contract_id,
        count(distinct case when va.variance_created_at > pc.first_payroll_approved_at then va.g2n_report_item_id end)
            as count_variances_post_approval

    from {{ ref('fact_payroll_processing') }} as pp
        left join variances as va
            on
                pp.payroll_event_id = va.payroll_event_id
                and pp.contract_id = va.contract_id
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_id = pc.payroll_event_id
    group by pp.payroll_event_id, pp.contract_id
),

agg_assignment as (
    select
        calendar_activity_date,
        legal_entity_id,
        listagg(distinct assigned_email, ', ') as prm_assigned_email,
        listagg(distinct assigned_full_name, ', ') as prm_assigned_name

    from {{ ref('int_entity_assignments_activity') }}
    where assigned_role = 'PRM'
    group by calendar_activity_date, legal_entity_id
),

payment_requests as (
    select
        legal_entity_id,
        payroll_event_id,
        beneficiary_id as contract_oid,
        request_created_at,
        request_updated_at,
        request_deleted_at,
        request_completed_at
    from {{ ref('fact_payment_requests') }}
    qualify row_number() over (partition by payroll_event_id, beneficiary_id order by request_created_at desc) = 1
),

count_rejection_events as (
    select
        payroll_event_id,
        count(distinct payroll_event_step_id) as count_rejection_events
    from {{ ref('stg_deel_employment__payroll_event_steps') }}
    where action = 'REJECT'
    group by payroll_event_id
),

deelers as (
    select
        d.*,
        c.contract_oid,
        c.contract_id
    from {{ ref('dim_deelers_categorization') }} as d
        left join {{ ref('int_contracts') }} as c
            on d.hris_profile_id = c.hris_profile_id
),

payroll_comp as (
    select
        payroll_legal_entity_id,
        min(entity_mapped_at) as first_entity_mapped_at
    from {{ ref('fact_payroll_components') }}
    where entity_mapped_at is not null
    group by payroll_legal_entity_id
),

sgp_insourced_orgs as (
    select distinct organization_id
    from {{ ref('product_admin_tags') }}
    where tag_name = 'sgp insource' --tag id 2735
),

paygroup_orgs as (
    select distinct organization_id
    from {{ ref('product_admin_tags') }}
    where tag_id in ({{ paygroup_tag_ids() }})
),

quality_join as (
    select
        pp.* exclude (unique_key),
        coalesce(datediff(day, pc.expected_payroll_submission_date, pc.last_payroll_submitted_at) >= 2, false)
            as was_payroll_submission_late_more_than_2days,
        coalesce(date_trunc(day, pc.last_payroll_submitted_at) > pc.expected_payroll_submission_date, false)
            as was_payroll_submission_late,
        datediff(day, pc.expected_payroll_submission_date, pc.last_payroll_submitted_at) as payroll_submission_datediff,
        datediff(day, pp.expected_payslips_published_date, pp.last_payslip_published_at) as payslip_publishing_datediff,
        iff(
            pp.experience_type = 'EOR',
            true,
            iff(
                was_payroll_submission_late = true,
                true,
                iff(
                    rl.cycle_rerun_driver in ('Client Driven', 'Neutral'),
                    true,
                    coalesce(
                        date_trunc(day, pc.last_payroll_published_at) <= pc.expected_payroll_publishing_date,
                        false
                    )
                )
            )
        ) as was_payroll_published_ontime_check,
        iff(
            pp.experience_type = 'EOR',
            true,
            coalesce(
                date_trunc(day, pc.last_payroll_published_at) <= pc.expected_payroll_publishing_date,
                false
            )
        )
            as was_payroll_published_ontime,
        coalesce(pc.last_payroll_published_at is null and fs.entity_first_submitted_at < pc.cycle_start_date, false)
            as was_payroll_not_published,
        coalesce(
            fs.entity_first_submitted_at < pc.cycle_start_date
            and datediff(day, pc.expected_payroll_publishing_date, pc.last_payroll_published_at) >= 1,
            false
        )
            as was_payroll_published_late_1day_plus,
        pc.last_payroll_published_at,
        fs.entity_first_submitted_at,
        pc.last_payroll_submitted_at,
        pc.expected_payroll_submission_date,
        pc.expected_pay_date,
        pc.payroll_submission_status,
        pc.payroll_publishing_status,
        pc.payroll_approval_status,
        case
            when pp.expected_payslips_published_date is null then 'missing_calendar'
            when date_trunc(day, pp.last_payslip_published_at) <= pp.expected_payslips_published_date then 'on_time'
            when date_trunc(day, pp.last_payslip_published_at) > pp.expected_payslips_published_date then 'late'
            when pp.last_payslip_published_at is null and pp.expected_payslips_published_date < current_date() then 'overdue'
            when pp.expected_payslips_published_date > current_date() then 'due_later'
        end as payslip_publishing_status,
        case
            when pp.payroll_payment_method = 'SELF' then 'self_payment'
            when pc.expected_pay_date is null then 'missing_calendar'
            when coalesce(pr.request_created_at, pp.last_request_created_at) is null then 'missing_payment'
            when date_trunc(day, coalesce(pr.request_created_at, pp.last_request_created_at)) <= pc.expected_pay_date then 'on_time'
            when date_trunc(day, coalesce(pr.request_created_at, pp.last_request_created_at)) > pc.expected_pay_date then 'late'
        end as payment_request_status,
        coalesce(date_trunc(day, pc.first_payroll_approved_at) > pc.expected_payroll_approval_date, false) as was_payroll_approved_late,
        coalesce(date_trunc(day, pp.last_payslip_published_at) <= pp.expected_payslips_published_date, false) as has_payslip_published_ontime,
        case
            when pp.last_payslip_published_at is null then false
            when date_trunc('day', pc.first_payroll_approved_at) > pc.expected_payroll_approval_date then true
            when date_trunc('day', pp.last_payslip_published_at) <= pp.expected_payslips_published_date then true
            else false
        end as has_payslip_published_ontime_justified,
        coalesce(gc.count_g2n_after_payroll_published > 0, false) as has_g2n_generated_after_payroll_published,
        coalesce(
            coalesce(i.count_items_adjusted_on_payroll_report, 0) = 0
            and coalesce(pd.count_payslips_deleted_after_publishing, 0) = 0
            and coalesce(r.count_rejected_by_client > 0, false) = false,
            false
        ) as was_cycle_accurate,
        coalesce(pd.count_payslips_deleted_after_publishing > 0, false) as has_payslip_deleted,
        coalesce(pd.count_packages_rejected > 0, false) as has_package_rejected,
        payslip_publishing_status = 'late' or payslip_publishing_status = 'overdue' as is_payslip_published_late,
        coalesce(r.count_rejection > 0, false) as was_rejected,
        iff(
            rl.cycle_rerun_driver in ('Client Driven', 'Neutral'),
            false,
            coalesce(r.count_rejected_by_client > 0, false)
        ) as was_rejected_by_client,
        iff(
            rl.cycle_rerun_driver in ('Client Driven', 'Neutral'),
            false,
            coalesce(r.count_rejected_by_client >= 2, false)
        ) as was_rejected_by_client_2plus,
        coalesce(pc.first_payroll_reverted_at is not null, false) as was_payroll_reverted,
        case
            when pp.payroll_payment_method = 'SELF' then true
            when was_payroll_approved_late = true then true
            else coalesce(
                date_trunc('day', coalesce(pr.request_created_at, pp.last_request_created_at))::date
                <= pc.expected_pay_date::date,
                false
            )
        end as was_payment_ontime,
        coalesce(cc.error_pcc_messages_per_contract > 0, false) as has_customer_contact,
        iff(
            rl.cycle_rerun_driver in ('Client Driven', 'Neutral'),
            true,
            coalesce(gcc.count_g2n_content_changed = 0, false)
        ) as has_single_g2n_uploaded,
        coalesce(gc.count_g2n > 2, false) as g2n_regen_over_2,
        coalesce(pd.count_payslips_uploaded_after_publishing_date > 0, false) as has_payslip_reuploaded_after_publishing_date,
        gc.count_g2n,
        gcc.count_g2n_content_changed,
        gc.count_deleted_g2n,
        gc.count_g2n_after_payroll_published,
        lr.count_liability,
        lr.count_liability_packages,
        rcc.count_liabilities_content_changed,
        iff(
            pp.experience_type in ('GP', 'EOR') and pp.payroll_legal_entity_country_code = 'US',
            false,
            iff(
                rl.cycle_rerun_driver in ('Client Driven', 'Neutral'),
                false,
                iff(
                    rcc.count_liabilities_content_changed >= 2,
                    true,
                    false
                )
            )
        ) as liability_content_changed_2plus,
        iff(
            rl.cycle_rerun_driver in ('Client Driven', 'Neutral'),
            false,
            coalesce(gcc.count_g2n_content_changed >= 2, false)
        ) as has_g2n_content_changed_2plus,
        iff(
            pp.experience_type in ('GP', 'EOR') and pp.payroll_legal_entity_country_code = 'US',
            true,
            iff(
                rl.cycle_rerun_driver in ('Client Driven', 'Neutral'),
                true,
                coalesce(rcc.count_liabilities_content_changed = 0, false)
            )
        ) as has_single_liability_uploaded,
        r.count_rejection,
        r.count_rejected_by_client,
        i.count_items_adjusted_on_payroll_report,
        pd.count_packages_rejected,
        pd.count_payslips_deleted_after_publishing,
        pd.count_payslips_uploaded_after_publishing_date,
        cc.error_pcc_messages_per_contract as count_error_pcc_messages_per_contract,
        cc.ticket_last_solved_or_closed_at,
        coalesce(cc.ticket_last_solved_or_closed_at > pp.last_payslip_published_at, false) as has_support_ticket_closed_after_publish,
        qa_flag.count_flags_before_published,
        coalesce(coalesce(qa_flag.count_flags_before_published, 0) = 0, false) as has_no_qa_flags_before_publish,
        p2.has_termination_completed_ontime,
        p3.has_timeoff_completed_ontime,
        p4.has_datachange_completed_ontime,
        case when rerun.count_drivers > 1 then 'Both' else rerun.rerun_driver end as rerun_driver,
        rerun.count_reruns,
        va.count_variances_post_approval,
        coalesce(va.count_variances_post_approval > 0, false) as has_net_pay_variance_post_approval,
        ea.prm_assigned_email,
        ea.prm_assigned_name,
        cre.count_rejection_events,
        coalesce(pc.first_payroll_approved_at is not null or pc.experience_type = 'EOR', false) as was_payroll_cycle_approved,
        rl.cycle_rerun_driver,
        not coalesce(
            com.first_entity_mapped_at is null
            or pc.expected_payroll_submission_date is null
            or date_trunc('day', com.first_entity_mapped_at) > pc.expected_payroll_submission_date, false
        ) as has_payroll_component_enabled,
        com.first_entity_mapped_at as first_payroll_component_enabled_at,
        sgp.organization_id is not null as is_sgp_insource_org,
        pyg.organization_id is not null as is_paygroup_org


    from
        {{ ref('fact_payroll_processing') }} as pp
        left join
            {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_id = pc.payroll_event_id
        left join
            g2n_by_cycle as gc
            on pp.payroll_event_id = gc.payroll_event_id
        left join
            liability_report as lr
            on pp.payroll_event_id = lr.payroll_event_id
        left join
            rejection_metrics as r
            on pp.payroll_event_id = r.payroll_event_id
        left join adjustments_per_payslip as i
            on
                pp.payroll_event_id = i.payroll_event_id
                and pp.contract_oid = i.contract_oid
        left join payslip_deleted as pd
            on
                pp.payroll_event_id = pd.payroll_event_id
                and pp.contract_oid = pd.contract_oid
        left join customers_contact as cc
            on
                pp.payroll_event_id = cc.payroll_event_id
                and pp.contract_oid = cc.contract_oid
        left join count_reports_content_changed as rcc
            on
                pp.payroll_event_id = rcc.payroll_event_id
        left join count_g2n_content_changed as gcc
            on pp.payroll_event_id = gcc.payroll_event_id
        left join qa_flag
            on pp.payroll_event_id = qa_flag.payroll_event_id
        left join pcc_tasks as p2
            on
                pp.payroll_event_id = p2.payroll_event_id
                and p2.task_template_id = 2
        left join pcc_tasks as p3
            on
                pp.payroll_event_id = p3.payroll_event_id
                and p3.task_template_id = 3
        left join pcc_tasks as p4
            on
                pp.payroll_event_id = p4.payroll_event_id
                and p4.task_template_id = 4
        left join first_submit as fs
            on pp.payroll_legal_entity_id = fs.payroll_legal_entity_id
        left join rerun_agg as rerun
            on pp.payroll_event_id = rerun.payroll_event_id
        left join va_agg as va
            on
                pp.payroll_event_id = va.payroll_event_id
                and pp.contract_id = va.contract_id
        left join agg_assignment as ea
            on
                pp.payroll_legal_entity_id = ea.legal_entity_id
                and pp.cycle_end_date = ea.calendar_activity_date
        left join payment_requests as pr
            on
                pp.payroll_event_id = pr.payroll_event_id
                and pp.contract_oid = pr.contract_oid
        left join count_rejection_events as cre
            on pp.payroll_event_id = cre.payroll_event_id
        left join deelers as dl
            on pp.contract_oid = dl.contract_oid
        left join rerun_label as rl
            on pp.payroll_event_id = rl.payroll_event_id
        left join payroll_comp as com
            on pp.payroll_legal_entity_id = com.payroll_legal_entity_id
        left join sgp_insourced_orgs as sgp
            on pc.organization_id = sgp.organization_id
        left join paygroup_orgs as pyg
            on pc.organization_id = pyg.organization_id
    -- filtering out internal Deel contracts
    where dl.contract_oid is null
),

quality_cat as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(['payroll_event_id','contract_oid']) }} as unique_key,
        case
            when payment_request_status = 'late' then 'bad'
            when payment_request_status = 'missing_calendar' then 'missing_calendar'
            when payment_request_status = 'missing_payment' then 'missing_payment'
            when
                has_payslip_published_ontime_justified = true
                and was_payment_ontime = true
                and has_g2n_generated_after_payroll_published = false
                and has_customer_contact = false
                and was_rejected = false
                and was_cycle_accurate = true
                then 'perfect'
            else 'satisfactory'
        end as contract_payroll_quality,
        case
            when
                payment_request_status = 'missing_calendar'
                then 'missing_calendar'
            when payment_request_status = 'missing_payment' then 'missing_payment'
            when
                was_payment_ontime = false
                or was_payroll_not_published = true
                then 'bad'
            when
                has_payslip_published_ontime_justified
                = true
                and was_payment_ontime = true
                and was_payroll_published_ontime_check = true
                then 'perfect'
            else 'satisfactory'
        end as payroll_external_timeliness,
        case
            when
                has_payslip_deleted = true
                or has_customer_contact = true
                or liability_content_changed_2plus = true
                or has_g2n_content_changed_2plus = true
                or was_rejected_by_client_2plus = true
                then 'bad'
            when
                has_single_g2n_uploaded = true
                and has_single_liability_uploaded = true
                and was_rejected_by_client = false
                -- and has_termination_completed_ontime
                -- and has_timeoff_completed_ontime
                -- and has_datachange_completed_ontime
                then 'perfect'
            else 'satisfactory'
        end as payroll_accuracy,
        case
            when
                payment_request_status = 'missing_calendar'
                then 'missing_calendar'
            when payment_request_status = 'missing_payment' then 'missing_payment'
            when
                was_payment_ontime = false
                or has_payslip_deleted = true
                or has_customer_contact = true
                or liability_content_changed_2plus = true
                or has_g2n_content_changed_2plus = true
                or was_rejected_by_client_2plus = true
                or was_payroll_not_published = true
                then 'bad'
            when
                has_payslip_published_ontime_justified = true
                and was_rejected_by_client = false
                and was_payment_ontime = true
                and has_single_g2n_uploaded = true
                and has_single_liability_uploaded = true
                -- updated field for nesting logic
                and was_payroll_published_ontime_check = true
                -- and has_termination_completed_ontime
                -- and has_timeoff_completed_ontime
                -- and has_datachange_completed_ontime
                then 'perfect'
            else 'satisfactory'
        end as contract_payroll_quality_v2
    from quality_join
),

final as (
    select
    -- IDs
    /* employee / employment fields */
        unique_key,
        employment_payroll_event_id,
        employment_id,
        contract_oid,
        contract_id,
        worker_profile_id,
        worker_user_id,
        /* payroll cycle fields */
        payroll_event_id,
        /* client fields */
        payroll_legal_entity_id,
        payroll_organization_id,
        /* G2N fields */
        g2n_report_id,
        /* payout request fields */
        payout_request_id,
        payout_package_id,
        third_party_id,
        /* payslips fields */
        payslip_id,
        payroll_package_id,

        -- STRINGS
        /* employee / employment fields */
        contract_type_main,
        employee_status,
        /* payroll cycle fields */
        payroll_cycle_reference,
        cycle_state,
        payroll_event_type,
        experience_type,
        cycle_action_state,
        payroll_payment_method,
        cycle_rerun_driver,
        /* client fields */
        payroll_organization_name,
        payroll_legal_entity_name,
        payroll_legal_entity_country_code,
        /* G2N fields */
        /* payout request fields */
        payout_request_status,
        payout_request_payment_timeliness,
        /* payslips fields */
        last_payslip_status,
        /*payroll quality metrics */
        payroll_submission_status,
        payroll_publishing_status,
        payroll_approval_status,
        payslip_publishing_status,
        payment_request_status,
        contract_payroll_quality,

        -- NUMERICS
        /* employee / employment fields */
        /* payroll cycle fields */
        payroll_current_version,
        /* client fields */
        /* G2N fields */
        base_salary,
        gross_pay,
        net_pay,
        paid_through_deel,
        not_paid_through_deel,
        employer_cost,
        funding_amount,
        /* payout request fields */
        payout_request_amount,
        /* payroll quality fields */
        payroll_submission_datediff,
        payslip_publishing_datediff,
        count_g2n,
        count_g2n_content_changed,
        count_liability,
        count_liability_packages,
        count_liabilities_content_changed,
        count_deleted_g2n,
        count_g2n_after_payroll_published,
        count_rejection,
        count_rejected_by_client,
        count_items_adjusted_on_payroll_report,
        count_packages_rejected,
        count_payslips_deleted_after_publishing,
        count_payslips_uploaded_after_publishing_date,
        count_reruns,
        count_variances_post_approval,
        count_rejection_events,


        -- BOOLEANS
        /* employee / employment fields */
        /* payroll cycle fields */
        is_soft_gp_enabled,
        has_embedded_payroll_enabled,
        has_cycle_g2n_blocking_errors,
        /* client fields */
        /* G2N fields */
        /* payout request fields */
        last_request_created_at,
        last_request_approved_at,
        last_request_payment_done_at,
        /* payslips fields */
        /* payroll quality boolean */
        was_payroll_submission_late,
        was_payroll_submission_late_more_than_2days,
        has_payslip_published_ontime,
        has_payslip_published_ontime_justified,
        has_payslip_reuploaded_after_publishing_date,
        has_package_rejected,
        has_payslip_deleted,
        has_single_g2n_uploaded,
        g2n_regen_over_2,
        has_single_liability_uploaded,
        liability_content_changed_2plus,
        has_g2n_content_changed_2plus,
        was_cycle_accurate,
        was_rejected,
        was_rejected_by_client,
        was_rejected_by_client_2plus,
        was_payroll_reverted,
        was_payment_ontime,
        has_customer_contact,
        has_support_ticket_closed_after_publish,
        has_no_qa_flags_before_publish,
        has_termination_completed_ontime,
        has_timeoff_completed_ontime,
        has_datachange_completed_ontime,
        was_payroll_published_ontime,
        was_payroll_published_ontime_check,
        was_payroll_not_published,
        was_payroll_published_late_1day_plus,
        has_net_pay_variance_post_approval,
        was_payroll_cycle_approved,
        was_payroll_approved_late,
        has_payroll_component_enabled,
        is_sgp_insource_org,
        is_paygroup_org,

        -- DATES
        /* employee / employment fields */
        /* payroll cycle fields */
        cycle_start_date,
        cycle_lock_at,
        cycle_end_date,
        /* client fields */
        /* G2N fields */
        /* payout request fields */
        payout_request_due_date,
        /* payslips fields */
        expected_payslips_published_date,
        expected_pay_date,
        last_payroll_published_at,
        entity_first_submitted_at,

        -- TIMESTAMPS
        /* employee / employment fields */
        /* payroll cycle fields */
        payroll_event_created_at,
        first_payroll_component_enabled_at,
        /* client fields */
        /* G2N fields */
        /* payout request fields */
        /* payslips fields */
        last_payslip_created_at,
        last_payslip_published_at,
        ticket_last_solved_or_closed_at,

        /* new quality metrics */
        contract_payroll_quality_v2,
        payroll_external_timeliness,
        payroll_accuracy,
        rerun_driver,
        prm_assigned_email,
        prm_assigned_name



    from quality_cat
)

select *
from final
