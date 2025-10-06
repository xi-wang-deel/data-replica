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

int_contracts as (
    select *
    from {{ ref('int_contracts') }}
    where
        is_likely_fake_contract = false
),

int_eor_termination_flows as (
    select *
    from {{ ref('int_eor_termination_flows') }}
    where
        status != 'CANCELLED'
        and cancelled_at is null
    qualify row_number() over (partition by eor_contract_id order by created_at desc) = 1
),

stg_ops_process_changelog as (
    select *
    from {{ ref('stg_google_sheets_deel__ops_process_changelog') }}
    where sla_target_seconds is not null
),

mobility_process_timestamps as ( -- CTE to get relevant mobility timestamps for GSC
    select
        process_id,
        min(case when process_status_name = 'New' then created_at end) as new_started_at,
        min(case when process_status_name = 'Case_Assignment' then created_at end) as case_assignment_started_at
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
        case_type_name as task_subtype,
        created_at as started_at,
        completed_at,
        null as assignee_id,
        datediff(second, created_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('created_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds,
        country as country_code,
        null as sla_target_at,
        used_petition_ai as was_ai_involved,
        false as was_fully_ai_handled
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
        iff(has_work_visa, 'with_visa', 'without_visa') as task_subtype,
        quote_requested_at as started_at,
        eor_signed_ea_at as completed_at,
        null as assignee_id,
        datediff(second, quote_requested_at, eor_signed_ea_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('quote_requested_at', 'eor_signed_ea_at') }} as time_to_complete_business_seconds,
        datediff(second, additional_docs_submitted_date, eor_signed_ea_at) as processing_time_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('additional_docs_submitted_date', 'eor_signed_ea_at') }} as processing_time_business_seconds,
        contract_country as country_code,
        raw_start_date as sla_target_at,
        false as was_ai_involved,
        false as was_fully_ai_handled
    from int_eor_contracts
    where additional_docs_submitted_date is not null
),

hrx_verification_letters as (
    select
        e.contract_oid::string as task_id,
        'contract_oid' as task_id_type,
        'HR Experience' as team,
        team as operational_unit,
        'verification_letters' as task_type,
        lower(letters.custom_letter_type_key) as task_subtype,
        letters.created_at as started_at,
        letters.created_at as completed_at,
        null as assignee_id,
        datediff(second, e.created_at, e.created_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('e.created_at', 'e.created_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds,
        e.contract_country as country_code,
        null as sla_target_at,
        true as was_ai_involved,
        true as was_fully_ai_handled
    from {{ ref('int_eor_employment_verification_letter_requests') }} as letters
        inner join int_eor_contracts as e
            on letters.eor_contract_id = e.eor_contract_id
    where letters.is_downloaded = true
),

hrx_offboarding_tasks as (
    select
        e.contract_oid::string as task_id,
        'contract_oid' as task_id_type,
        'HR Experience' as team,
        team as operational_unit,
        'eor_offboarding' as task_type,
        lower(t.type) as task_subtype,
        t.created_at as started_at,
        t.deposit_refund_step__confirmed_at as completed_at,
        null as assignee_id,
        datediff(second, t.created_at, t.end_date) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('t.created_at', 't.deposit_refund_step__confirmed_at') }} as time_to_complete_business_seconds,
        iff(t.end_date is null, null, t.employee_experience_processing_time_hours) * 3600 as processing_time_calendar_seconds,
        iff(t.end_date is null, null, t.employee_experience_processing_time_business_hours) * 3600 as processing_time_business_seconds,
        e.contract_country as country_code,
        null as sla_target_at,
        t.is_automated_resignation_flow_enabled_on_country as was_ai_involved,
        t.is_automated_resignation_flow_enabled_on_country as was_fully_ai_handled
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
        {{ datediff_seconds_excluding_weekends('started_at', 'a.amendment_ea_sent_signed_by_employee_timestamp') }}
            as time_to_complete_business_seconds,
        datediff(second, started_at, a.amendment_ea_sent_to_employee_first_timestamp) as processing_time_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('started_at', 'a.amendment_ea_sent_to_employee_first_timestamp') }}
            as processing_time_business_seconds,
        e.contract_country as country_code,
        null as sla_target_at,
        a.amendment_type in ('AUTOMATED', 'INSTANT') as was_ai_involved,
        a.amendment_type in ('AUTOMATED', 'INSTANT') as was_fully_ai_handled
    from {{ ref('int_eor_amendment_flows') }} as a
        inner join int_eor_contracts as e -- inner join to filter out fake quotes and duplicates
            on a.eor_contract_id = e.eor_contract_id
),

payment_ops_events as (
    select
        pe.profile_event_id::string as task_id,
        'profile_event_id' as task_id_type,
        'FinTech' as team,
        team as operational_unit,
        pe.type as task_type,
        null as task_subtype,
        pe.created_at as started_at,
        pe.created_at as completed_at, --using this as a proxy until we configure out an actual completed timestamp
        null as assignee_id,
        datediff(second, pe.created_at, completed_at) as time_to_complete_calendar_seconds,
        time_to_complete_calendar_seconds as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_calendar_seconds as processing_time_business_seconds,
        null as country_code,
        null as sla_target_at,
        false as was_ai_involved,
        false as was_fully_ai_handled
    from {{ ref('stg_deel_public__profile_events') }} as pe
    left join {{ ref('fact_withdrawals') }} as fw
        on pe.withdrawal_id = fw.withdrawal_id
    where
        pe.type in (
            'invoices.payment_approved',
            'invoices.processed',
            'invoices.refunded',
            'withdrawal_notification.updated',
            'withdrawals.cancelled',
            'withdrawals.paid',
            'payments.transaction.review_status_changed'
        )
        and pe.actor_type = 'AdminAgent'
        and coalesce(pe.actor_id, '-100') not in ('-100', '430') -- exclude system and alex@deel.com
        and (fw.withdrawal_amount_usd < 25000 or fw.withdrawal_amount_usd is null) -- exclude withdrawals higher 25K
),

gsc_expenses as (
    select
        adj.adjustments_id::string as task_id,
        'adjustments_id' as task_id_type,
        'Global Service Center' as team,
        'Payroll Operations' as operational_unit,
        'expenses' as task_type,
        null as task_subtype,
        adj.reviewed_at as started_at,
        adj.last_verified_at as completed_at,
        adj.last_verified_by_user_id as assignee_id,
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
        ) as processing_time_business_seconds,
        c.contract_country as country_code,
        null as sla_target_at,
        (adj.ai_review_result is not null) as was_ai_involved,
        (adj.ai_review_result is not null and adj.last_verifier_email is null) as was_fully_ai_handled
    from {{ ref('int_adjustments') }} as adj
        inner join int_contracts as c -- remove fake, duplicated contracts
            on adj.contract_oid = c.contract_oid
    where
        adj.payroll_verification_status not in ('AWAITING_REVIEW', 'PROCESSED_WITHOUT_REVIEW')
        and adj.reviewed_at is not null -- remove expenses that have not been reviewed by the client
),

gsc_tax_documents as (
    select
        doc.employee_tax_document_id::string as task_id,
        'employee_tax_document_id' as task_id_type,
        'Global Service Center' as team,
        'Payroll Operations' as operational_unit,
        'tax_forms' as task_type,
        null as task_subtype,
        doc.created_at as started_at,
        doc.last_approval_at as completed_at,
        doc.last_approval_user_id as assignee_id,
        datediff(second, doc.created_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('doc.created_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds,
        doc.country as country_code,
        null as sla_target_at,
        doc.first_approval_user_id in (-123, -54321) as was_ai_involved,
        doc.last_approval_user_id in (-123, -54321) as was_fully_ai_handled
    from
        {{ ref('int_employee_tax_documents') }} as doc
        left join {{ ref('int_profile') }} as first_approver
            on doc.first_approval_user_id = first_approver.user_id
        left join {{ ref('int_profile') }} as last_approver
            on doc.last_approval_user_id = last_approver.user_id
    where
        (coalesce(first_approver.email, '') ilike '%deel.com' or coalesce(first_approver.email, '') = 'bot@letsdeel') -- is bot or Deel
        and (coalesce(last_approver.email, '') ilike '%deel.com' or coalesce(last_approver.email, '') = 'bot@letsdeel')
    group by all
),

gsc_ai_on_demand_payroll as (
    select
        odp.on_demand_payroll_id::string as task_id,
        'on_demand_payroll_id' as task_id_type,
        'Global Service Center' as team,
        'Payroll Operations' as operational_unit,
        'on_demand_payroll' as task_type,
        null as task_subtype,
        odp.created_at as started_at,
        odp.deel_reviewed_at as completed_at,
        g2n.updater_id as assignee_id,
        datediff(second, started_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('started_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds,
        odp.employment_country as country_code,
        null as sla_target_at,
        true as was_ai_involved,
        true as was_fully_ai_handled
    from
        {{ ref('int_on_demand_payroll') }} as odp
        left join {{ ref('int_g2n_reports') }} as g2n
            on odp.payroll_event_id = g2n.payroll_event_external_id
    where
        g2n.updater_id in (-54322)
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
        time_to_complete_business_seconds as processing_time_business_seconds,
        e.contract_country as country_code,
        null as sla_target_at,
        false as was_ai_involved,
        false as was_fully_ai_handled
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
        time_to_complete_business_seconds as processing_time_business_seconds,
        e.contract_country as country_code,
        null as sla_target_at,
        false as was_ai_involved,
        false as was_fully_ai_handled
    from {{ ref('stg_deel_public__i9_sections_2') }} as i9_2
        inner join int_eor_contracts as e
            on i9_2.contract_id = e.eor_employee_contract_id
    where i9_2.created_at < '2025-06-09' -- switched to WB on this date
),

gsc_mobility_cases as (
    select
        process.case_id::string as task_id,
        'case_id' as task_id_type,
        iff(
            process_timestamp.new_started_at > '2025-07-31',
            'Immigration & Mobility',
            'Global Service Center'
        ) as team, -- from August onwards, the GSC GIX team moved under the main GIX team, so the tasks need to be transitioned
        'Immigration & Mobility' as operational_unit,
        'us_application' as task_type,
        doc.document_type_name as task_subtype,
        process_timestamp.new_started_at as started_at,
        process_timestamp.case_assignment_started_at as completed_at,
        null as assignee_id,
        datediff(second, started_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('started_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds,
        cases.country as country_code,
        null as sla_target_at,
        false as was_ai_involved,
        false as was_fully_ai_handled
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
    from hrx_verification_letters

    union all

    select *
    from payment_ops_events

    union all

    select *
    from gsc_expenses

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

    union all

    select *
    from gsc_ai_on_demand_payroll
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
        iff(sla.sla_target_seconds is not null, sla.formatted_sla_name, null) as processing_time_sla_name,
        null as assignee_email,
        null as tool_status,
        t.country_code,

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
        t.sla_target_at,

        -- Booleans
        null as is_resolution_time_sla_target_in_business_hours,
        sla.is_sla_in_business_hours as is_processing_time_sla_target_in_business_hours, -- temp until next PR when i update to admin SLAs
        null as is_resolution_time_sla_breached, -- temp until next PR when i update to admin SLAs
        sla.sla_target_seconds < iff(sla.is_sla_in_business_hours, t.processing_time_business_seconds, t.processing_time_calendar_seconds) as is_processing_time_sla_breached, -- temp until next PR when i update to admin SLAs
        (t.sla_target_at < coalesce(t.completed_at, current_timestamp)) as is_on_time_completion_sla_breached,
        t.was_ai_involved,
        t.was_fully_ai_handled,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['t.task_id', 't.task_id_type', 't.task_type', 't.started_at']) }} as unique_key

    from unioned_tasks as t

        left join stg_ops_process_changelog as sla
            on
                iff(sla.granularity = 'sub_process', t.task_subtype, t.task_type) = sla.process_join_key
                and t.team = sla.team
                and t.started_at between sla.effective_from and sla.effective_to
)

select *
from final
