-- rpt_eor_payroll_cycle_quality_v2.sql

-- This version of EOR payroll quality uses new logic sourced from fact_payroll_processing, which will replace the legacy logic around November–December 2024

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['bi_daily']
) }}



with
payslips as (
    select
        fp.payroll_event_external_id,
        count(distinct fp.payslip_id) as count_payslips,
        count(distinct fp.contract_oid) as count_contracts_with_payslips,
        count(distinct case when fp.payslip_published_at is null then fp.contract_oid end) as count_contracts_no_published_payslip,
        count(
            distinct
            case when sp.payslip_deleted_at is not null then fp.payslip_id end
        ) as count_payslips_deleted,
        count(
            distinct
            case when fp.payslip_published_at is not null then fp.payslip_id end
        ) as count_payslips_published,
        count(
            distinct case when sp.payslip_deleted_at > fp.payslip_published_at then fp.payslip_id end
        ) as count_payslips_deleted_after_publishing,
        count(distinct case when fp.payslip_publishing_status in ('on_time', 'early') then fp.payslip_id end)
            as count_payslips_published_on_time,
        count(distinct case when fp.payslip_publishing_status in ('late') then fp.payslip_id end)
            as count_contracts_late_payslips

    from {{ ref('fact_payslips') }} as fp
        left join {{ ref('stg_deel_public__payslips') }} as sp
            on fp.payslip_id = sp.payslip_id
    group by 1
),

corrected_payslip_packages as (
    select
        payroll_event_external_id,
        count(distinct payroll_package_id) as total_payroll_packages,
        sum(case when is_correction = 'true' then 1 else 0 end) as count_corrected_payroll_packages,
        count(distinct case when package_type in ('payslips') then payroll_package_id end) as count_payslip_packages,
        sum(case when package_type in ('payslips') and is_correction = 'true' then 1 else 0 end) as count_corrected_payslip_packages
    from
        {{ ref('payroll_packages') }}
    where payroll_event_external_id is not null
    group by 1
),

payout_requests as (
    select
        payroll_event_id,
        contract_oid,
        payout_request_id,
        payout_package_id,
        payout_request_status,
        payout_request_payment_timeliness,
        last_request_created_at,
        last_request_approved_at,
        last_request_payment_done_at
    from {{ ref('fact_payroll_processing') }}
),

fact_pp as (
    select
        payroll_event_id,
        count(distinct case when date_trunc(day, created_at) <= due_date then payout_package_id end) as count_payout_packages_generated_ontime,
        count(distinct payout_package_id) as count_total_payout_packages

    from {{ ref('fact_payout_packages') }}
    group by 1
),

qa_flags as (
    select
        payroll_event_id,
        listagg(distinct qa_type, ', ') within group (order by qa_type) as qa_type,
        listagg(distinct flag_type, ', ') within group (order by flag_type) as flag_type,
        count(distinct flag_id) as count_qa_flag,
        count(distinct case when flag_status = 'pending' then flag_id end) as count_pending_flags
    from {{ ref('payroll_qa_flags') }}
    group by 1
),

g2n_versions as (
    select
        g.payroll_event_id,
        count(distinct g.async_task_id) as count_g2n_completed_version,
        count(distinct case when g.g2n_generation_ended_at > c.cycle_lock_at then g.async_task_id end)
            as count_g2n_uploaded_after_cutoff

    from {{ ref('fact_g2n_generation') }} as g
        left join {{ ref('fact_payroll_cycles') }} as c
            on g.payroll_event_id = c.payroll_event_id
    where g.g2n_generation_status = 'COMPLETED'
    group by 1
),

g2n_ontime as (
    select
        g.payroll_event_id,
        coalesce(g.g2n_generation_ended_at < c.expected_payroll_publishing_date, false) as was_g2n_uploaded_ontime,
        g.g2n_generation_ended_at as last_g2n_uploaded_at
    from {{ ref('fact_g2n_generation') }} as g
        left join {{ ref('int_payroll_calendar_steps_mapped') }} as c
            on g.payroll_event_id = c.payroll_event_id
    where
        g.g2n_generation_status = 'COMPLETED'
        and g.is_last_g2n_generation_in_cycle = true
),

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
            on z.last_chat_load_root_cause = rc.root_cause
    where
        1 = 1
        -- psm.payroll_step in ('PAYROLL_PACKAGE', 'PAYROLL_SUBMISSION')
        -- and psm.affected_employee_contract_id is not null
    group by 1
),

pp as (
    select
        pc.payroll_event_id,
        count(
            distinct
            case when pp.last_request_payment_done_at <= pc.expected_pay_date then pp.contract_oid end
        ) as count_payment_completed_ontime,
        count(
            distinct
            case when date_trunc(day, pp.last_request_created_at) > pc.expected_pay_date then pp.contract_oid end
        ) as count_payment_created_late,
        count(
            distinct
            case when pp.last_request_created_at <= pc.expected_pay_date then pp.contract_oid end
        ) as count_payment_created_ontime,
        count(
            distinct
            case when pp.last_request_created_at is null then pp.contract_oid end
        ) as count_missing_payments,
        count(distinct pp.contract_oid) as count_contracts_payroll_package

    from {{ ref('fact_payroll_cycles') }} as pc
        left join payout_requests as pp
            on pc.payroll_event_id = pp.payroll_event_id
    where
        pc.experience_type = 'EOR'
        and pc.payroll_event_type = 'REGULAR'
    group by 1
),

payroll_cycles as (
    select
        pc.payroll_event_id,
        e.legal_entity_name,
        pc.payroll_legal_entity_id,
        pc.payroll_cycle_reference,
        le.country_code,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.g2n_total_employees,
        payslips.count_contracts_with_payslips,
        payslips.count_contracts_no_published_payslip,
        payslips.count_payslips,
        pc.net_salaries,
        pc.expected_pay_date,
        pc.first_payroll_submitted_at,
        coalesce(qa.count_qa_flag, 0) as count_qa_flag,
        coalesce(qa.count_pending_flags, 0) as count_pending_flags,
        gv.count_g2n_completed_version,
        gv.count_g2n_uploaded_after_cutoff,
        go.was_g2n_uploaded_ontime,
        go.last_g2n_uploaded_at,
        pc.expected_payroll_submission_date,
        payslips.count_payslips_deleted,
        payslips.count_payslips_published,
        payslips.count_payslips_published_on_time,
        payslips.count_payslips_published_on_time / nullif(payslips.count_payslips_published, 0) as payslips_publish_ontime_rate,
        payslips.count_payslips_published / nullif(payslips.count_payslips, 0) as payslips_publish_rate,
        pp.count_payment_created_ontime / nullif(pp.count_contracts_payroll_package, 0) as payment_ontime_rate,
        payslips.count_payslips_deleted_after_publishing,
        payslips.count_contracts_late_payslips,
        pp.count_payment_completed_ontime,
        pp.count_payment_created_ontime,
        pp.count_contracts_payroll_package,
        pp.count_payment_created_late,
        pp.count_missing_payments,
        pm.error_pcc_messages_per_cycle,
        cpp.total_payroll_packages,
        cpp.count_corrected_payroll_packages,
        cpp.count_payslip_packages,
        cpp.count_corrected_payslip_packages,
        coalesce(fpp.count_total_payout_packages, 0) as count_total_payout_packages,
        coalesce(fpp.count_payout_packages_generated_ontime, 0) as count_payout_packages_generated_ontime,
        -- cn.count_credit_notes,
        datediff(day, e.created_at, pc.cycle_start_date) as entity_tenure_days,
        row_number() over (partition by pc.payroll_legal_entity_id order by pc.cycle_start_date asc) as cycle_order,
        coalesce(payslips.count_payslips_published_on_time / nullif(payslips.count_payslips_published, 0) >= 1, false)
            as was_payslip_ontime,
        coalesce(payslips.count_payslips_published / nullif(payslips.count_payslips, 0) < 1, false) as was_payslips_reuploaded,
        coalesce(gv.count_g2n_completed_version = 1, false) as has_single_g2n_upload,
        coalesce(coalesce(qa.count_qa_flag, 0) > 0, false) as has_qa_flags,
        coalesce(cpp.count_corrected_payroll_packages > 0, false) as has_corrected_payroll_packages,
        coalesce(pp.count_payment_created_ontime / nullif(pp.count_contracts_payroll_package, 0) >= 1, false) as was_payment_ontime

    from
        {{ ref('fact_payroll_cycles') }} as pc
        left join {{ ref('dim_legal_entity') }} as le
            on pc.payroll_legal_entity_id = le.legal_entity_id
        left join payslips
            on pc.payroll_event_id = payslips.payroll_event_external_id
        left join qa_flags as qa
            on pc.payroll_event_id = qa.payroll_event_id
        left join g2n_versions as gv
            on pc.payroll_event_id = gv.payroll_event_id
        left join g2n_ontime as go
            on pc.payroll_event_id = go.payroll_event_id
        left join pp
            on pc.payroll_event_id = pp.payroll_event_id
        left join pcc_messages as pm
            on pc.payroll_event_id = pm.payroll_event_id
        left join corrected_payslip_packages as cpp
            on pc.payroll_event_id = cpp.payroll_event_external_id
        left join fact_pp as fpp
            on pc.payroll_event_id = fpp.payroll_event_id
        -- left join agg_credit_note as cn
        -- on pc.payroll_event_id = cn.payroll_event_id
        left join {{ ref('dim_legal_entity') }} as e
            on pc.payroll_legal_entity_id = e.legal_entity_id
    where
        pc.experience_type = 'EOR'
        and pc.payroll_event_type = 'REGULAR'
        and pc.g2n_total_employees is not null

),

final as (
    select
        *,
        case
            when expected_pay_date is null then 'missing_calendar'
            when expected_pay_date::date > current_date() then 'in_progress'
            when count_missing_payments > 0 or count_contracts_payroll_package = 0 then 'missing_payment'
            when was_payment_ontime = false then 'bad'
            when
                was_payslip_ontime = true
                and was_payslips_reuploaded = false
                and was_payment_ontime = true
                --    and has_single_g2n_upload = true
                -- and has_qa_flags = false -- they all have qa flag
                -- and has_corrected_payroll_packages = false
                --    and was_payment_ontime = true
                then 'perfect'
            else 'satisfactory'
        end as cycle_quality
    from payroll_cycles
)

select * from final
