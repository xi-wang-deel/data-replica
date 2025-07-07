-- int_ops_workload_admin_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with int_eor_contracts as (
    select *
    from {{ ref('int_eor_contracts') }}
    where
        is_probable_fake_quote = false
        and is_duplicate = false
        and eor_type in ('deel', 'affiliate')
),

int_eor_termination_flows as (
    select *
    from {{ ref('int_eor_termination_flows') }}
    where
        status != 'CANCELLED'
        and cancelled_at is null
    qualify row_number() over (partition by eor_contract_id order by created_at desc) = 1
),

stg_ops_sla_targets as (
    select *
    from {{ ref('stg_google_sheets_deel__gsheet_ops_slas_targets') }}
    where sla_target_seconds is not null
),

mobility_process_timestamps as ( -- CTE to get relevant mobility timestamps for GSC
    select
        process_id,
        min(case when process_status_name = 'New' then created_at end) as new_started_at,
        min(case when process_status_name = 'Case_Assignment' then created_at end) as case_assignment_started_at,
    from {{ ref('int_mobility_process_stage_duration') }}
    group by all
),

mobility_tasks as (
    select
        case_id::string as task_id,
        'case_id' as task_id_type,
        'Immigration & Mobility' as team,
        team as operational_unit,
        iff(is_application_case, 'visa', 'non-visa') as task_type,
        null as task_subtype,
        created_at as started_at,
        completed_at,
        null as assignee_id,
        datediff(second, created_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('created_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds
    from {{ ref('int_mobility_cases') }}
    where
        organization_id != '34305' -- not Deel QA
        and case_migration_status = 'original'
),

hrx_onboarding_tasks as (
    select
        contract_oid::string as task_id,
        'contract_oid' as task_id_type,
        'HR Experience' as team,
        team as operational_unit,
        'eor_onboarding' as task_type,
        null as task_subtype,
        quote_requested_at as started_at,
        eor_signed_ea_at as completed_at,
        null as assignee_id,
        datediff(second, quote_requested_at, eor_signed_ea_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('quote_requested_at', 'eor_signed_ea_at') }} as time_to_complete_business_seconds,
        datediff(second, additional_docs_submitted_date, eor_signed_ea_at) as processing_time_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('additional_docs_submitted_date', 'eor_signed_ea_at') }} as processing_time_business_seconds
    from int_eor_contracts
    where additional_docs_submitted_date is not null
),

hrx_offboarding_tasks as (
    select
        e.contract_oid::string as task_id,
        'contract_oid' as task_id_type,
        'HR Experience' as team,
        team as operational_unit,
        'eor_offboarding' as task_type,
        t.type as task_subtype,
        t.created_at as started_at,
        t.end_date as completed_at,
        null as assignee_id,
        datediff(second, t.created_at, t.end_date) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('t.created_at', 't.end_date') }} as time_to_complete_business_seconds,
        iff(t.end_date is null, null, t.employee_experience_processing_time_hours) * 3600 as processing_time_calendar_seconds,
        iff(t.end_date is null, null, t.employee_experience_processing_time_business_hours) * 3600 as processing_time_business_seconds
    from int_eor_contracts as e
        inner join int_eor_termination_flows as t -- inner join to filter out fake quotes and duplicates
            on e.eor_contract_id = t.eor_contract_id
),

hrx_amendment_tasks as (
    select
        a.amendment_id::string as task_id,
        'amendment_id' as task_id_type,
        'HR Experience' as team,
        team as operational_unit,
        'amendment' as task_type,
        null as task_subtype,
        coalesce(a.amendment_submitted_by_client_timestamp, a.created_at) as started_at,
        a.amendment_ea_sent_signed_by_employee_timestamp as completed_at,
        null as assignee_id,
        datediff(second, started_at, a.amendment_ea_sent_signed_by_employee_timestamp) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('started_at', 'a.amendment_ea_sent_signed_by_employee_timestamp') }} as time_to_complete_business_seconds,
        datediff(second, started_at, a.amendment_ea_sent_to_employee_first_timestamp) as processing_time_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('started_at', 'a.amendment_ea_sent_to_employee_first_timestamp') }} as processing_time_business_seconds
    from {{ ref('int_eor_amendment_flows') }} as a
        inner join int_eor_contracts as e -- inner join to filter out fake quotes and duplicates
            on a.eor_contract_id = e.eor_contract_id
),

payment_ops_events as (
    select
        profile_event_id::string as task_id,
        'profile_event_id' as task_id_type,
        'Payment Operations' as team,
        team as operational_unit,
        type as task_type,
        null as task_subtype,
        created_at as started_at,
        created_at as completed_at, --using this as a proxy until we configure out an actual completed timestamp
        null as assignee_id,
        datediff(second, created_at, completed_at) as time_to_complete_calendar_seconds,
        time_to_complete_calendar_seconds as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_calendar_seconds as processing_time_business_seconds
    from {{ ref('stg_deel_public__profile_events') }}
    where
        type in (
            'invoices.payment_approved',
            'invoices.processed',
            'invoices.refunded',
            'withdrawal_notification.updated',
            'withdrawals.cancelled',
            'withdrawals.paid',
            'payments.transaction.review_status_changed'
        )
        and actor_type = 'AdminAgent'
        and coalesce(actor_id, '-100') not in ('-100', '430') -- exclude system and alex@deel.com
),

gsc_expenses as (
    select
        adj.adjustment_request_id::string as task_id,
        'adjustment_request_id' as task_id_type,
        'Global Service Center' as team,
        'Payroll' as operational_unit,
        'expenses' as task_type,
        null as task_subtype,
        adj.reviewed_at as started_at,
        adj.last_verified_at as completed_at,
        null as assignee_id,
        datediff(second, adj.reviewed_at, adj.last_verified_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('adj.reviewed_at', 'adj.last_verified_at') }} as time_to_complete_business_seconds,
        iff(
            adj.last_verified_at is null, null, --noqa
            round(coalesce(adj.hours_from_client_review_to_first_bop_verification*3600, 0) --noqa
                + coalesce(adj.hours_from_ready_to_followup_review_to_approval_or_now*3600, 0), 0) --noqa
        ) as processing_time_calendar_seconds,
        iff(
            adj.last_verified_at is null, null, --noqa
            round(coalesce(adj.business_hours_from_client_review_to_first_bop_verification*3600, 0) --noqa
                + coalesce(adj.business_hours_from_ready_to_followup_review_to_approval_or_now*3600, 0), 0) --noqa
        ) as processing_time_business_seconds
    from {{ ref('int_eor_adjustment_requests') }} as adj
        inner join int_eor_contracts as ec -- remove fake, duplicated contracts
            on adj.eor_contract_id = ec.eor_contract_id
    where
        adj.payroll_verification_status is not null
        and adj.bop_first_verified_at is not null
        and adj.reviewed_at is not null -- remove expenses that have not been reviewed by the client
),

gsc_payslips as (
    select distinct
        payslip.payslip_id::string as task_id,
        'payslip_id' as task_id_type,
        'Global Service Center' as team,
        'Payroll' as operational_unit,
        'payslips' as task_type,
        payslip.contract_type_main as task_subtype,
        case
            when payslip.contract_type_main in ('eor', 'peo') then payslip.payslip_created_at
            when payslip.contract_type_main = 'gp' then calendar.last_payroll_approved_at
        end as started_at,
        payslip.last_manual_approval_at as completed_at,
        null as assignee_id,
        datediff(second, started_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('started_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds
    from {{ ref('int_payslip_enriched') }} as payslip
        left join {{ ref('int_payroll_calendar_steps_mapped') }} as calendar
            on payslip.payroll_event_external_id = calendar.payroll_event_id
        inner join {{ ref('stg_deel_public__payslip_approvals') }} as approval
            on
                payslip.payslip_id = approval.payslip_id
                and approval.approver_user_id not in (-123, -54321) -- only count manual approvals
    where
        started_at is not null
),

gsc_tax_documents as (
    select
        doc.employee_tax_document_id::string as task_id,
        'employee_tax_document_id' as task_id_type,
        'Global Service Center' as team,
        'Payroll' as operational_unit,
        'tax_forms' as task_type,
        null as task_subtype,
        doc.created_at as started_at,
        doc.last_approval_at as completed_at,
        doc.last_approval_user_id as assignee_id,
        datediff(second, doc.created_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('doc.created_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds
    from
        {{ ref('int_employee_tax_documents') }} as doc
        left join {{ ref('int_profile') }} as first_approver
            on doc.first_approval_user_id = first_approver.user_id
        left join {{ ref('int_profile') }} as last_approver
            on doc.last_approval_user_id = last_approver.user_id
    where
        first_approval_user_id not in (-123) -- only count manual approvals
        and first_approver.email ilike '%deel.com'
        and last_approver.email ilike '%deel.com'
    group by all
),

gsc_i9_section_1 as (
    select
        i9_1.id::string as task_id,
        'i9_section_1_id' as task_id_type,
        'Global Service Center' as team,
        'HR Experience' as operational_unit,
        'i9_everify' as task_type,
        'i9_section_1' as task_subtype,
        i9_1.created_at as started_at,
        greatest_ignore_nulls(i9_1.approved_at, i9_1.rejected_at) as completed_at,
        null as assignee_id,
        datediff(second, i9_1.created_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('i9_1.created_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds
    from {{ ref('stg_deel_public__i9_sections_1') }} as i9_1
        inner join int_eor_contracts as e
            on i9_1.contract_id = e.eor_employee_contract_id
    where i9_1.created_at < '2025-06-09' -- switched to WB on this date
),

gsc_i9_section_2 as (
    select
        i9_2.id::string as task_id,
        'i9_section_2_id' as task_id_type,
        'Global Service Center' as team,
        'HR Experience' as operational_unit,
        'i9_everify' as task_type,
        'i9_section_2' as task_subtype,
        i9_2.created_at as started_at,
        greatest_ignore_nulls(i9_2.approved_at, i9_2.rejected_at) as completed_at,
        null as assignee_id,
        datediff(second, i9_2.created_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('i9_2.created_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds
    from {{ ref('stg_deel_public__i9_sections_2') }} as i9_2
        inner join int_eor_contracts as e
            on i9_2.contract_id = e.eor_employee_contract_id
    where i9_2.created_at < '2025-06-09' -- switched to WB on this date
),

gsc_mobility_cases as (
    select
        process.case_id::string as task_id,
        'case_id' as task_id_type,
        'Global Service Center' as team,
        'Immigration & Mobility' as operational_unit,
        'us_application' as task_type,
        doc.document_type_name as task_subtype,
        new_started_at as started_at,
        case_assignment_started_at as completed_at,
        null as assignee_id,
        datediff(second, started_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('started_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds
    from mobility_process_timestamps as process_timestamp
    left join {{ ref('int_mobility_processes') }} as process
        on process_timestamp.process_id = process.process_id
    left join {{ ref('int_mobility_cases') }} as cases
        on process.case_id = cases.case_id
    left join {{ ref('stg_deel_mobility__document_types') }} as doc
        on cases.document_type_id = doc.document_type_id
    where
        process_timestamp.new_started_at is not null -- only capture cases that went through NEW
        and process_timestamp.new_started_at > '2025-03-31' -- GSC tasks started in April for this
        and cases.country = 'US'
        and process.process_type_name = 'Application'
        and coalesce(doc.document_type_name, '') != 'O-1A'
),

unioned_tasks as (
    select *
    from mobility_tasks

    union all

    select *
    from hrx_onboarding_tasks

    union all

    select *
    from hrx_offboarding_tasks

    union all

    select *
    from hrx_amendment_tasks

    union all

    select *
    from payment_ops_events

    union all

    select *
    from gsc_expenses

    union all

    select *
    from gsc_payslips

    union all

    select *
    from gsc_tax_documents

    union all

    select *
    from gsc_i9_section_1 -- exclude from 9th june

    union all

    select *
    from gsc_i9_section_2

    union all

    select *
    from gsc_mobility_cases
),

final as (
    select
        -- IDs
        t.task_id,
        t.assignee_id::string as tool_assignee_id,
        t.assignee_id::string as deel_user_assignee_id,

        -- Strings
        'admin' as tool,
        t.task_id_type,
        t.team,
        t.operational_unit,
        t.task_type,
        t.task_subtype,
        null as resolution_time_sla_name,
        'Manually Set in Google Sheet' as processing_time_sla_name,
        null as assignee_email,
        null as tool_status,

        -- Numerics
        t.time_to_complete_calendar_seconds,
        t.time_to_complete_calendar_seconds as resolution_time_calendar_seconds, -- temp until next PR when i update to admin SLAs
        t.processing_time_calendar_seconds,
        t.time_to_complete_business_seconds as resolution_time_business_seconds, -- temp until next PR when i update to admin SLAs
        t.processing_time_business_seconds,
        null as resolution_time_sla_target_seconds, -- temp until next PR when i update to admin SLAs
        sla.sla_target_seconds as processing_time_sla_target_seconds, -- temp until next PR when i update to admin SLAs

        -- Timestamps
        t.started_at,
        t.completed_at,

        -- Booleans
        null as is_resolution_time_sla_target_in_business_hours,
        sla.is_sla_in_business_hours as is_processing_time_sla_target_in_business_hours, -- temp until next PR when i update to admin SLAs
        null as is_resolution_time_sla_breached, -- temp until next PR when i update to admin SLAs
        sla.sla_target_seconds < iff(sla.is_sla_in_business_hours, processing_time_business_seconds, processing_time_calendar_seconds) as is_processing_time_sla_breached, -- temp until next PR when i update to admin SLAs

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['t.task_id', 't.task_id_type', 't.task_type', 't.started_at']) }} as unique_key

    from unioned_tasks as t

        left join stg_ops_sla_targets as sla
            on t.task_type = sla.cleaned_process
)

select *
from final
