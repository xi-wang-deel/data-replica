-- int_ops_workload_prm_portal_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with last_cycle_activity as (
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

int_payslip_enriched as (
    select
        payslip.*,
        coalesce(pcc_activity.is_active = false, false) as is_pcc_cycle_deactivated,
        le.country_code,
        boolor_agg(approval.approver_user_id in (-123, -54321)) as was_ai_involved,
        booland_agg(approval.approver_user_id in (-123, -54321)) as was_fully_ai_handled
    from {{ ref('int_payslip_enriched') }} as payslip
    left join {{ ref('int_payroll_events') }} as events
        on payslip.payroll_event_external_id = events.payroll_event_id
    left join {{ ref('stg_deel_public__legal_entities') }} as le
        on events.payroll_legal_entity_id = le.legal_entity_id
    left join last_cycle_activity as pcc_activity
        on events.payroll_event_id = pcc_activity.payroll_event_id
    left join {{ ref('stg_deel_public__payslip_approvals') }} as approval
        on payslip.payslip_id = approval.payslip_id
    where payslip.payslip_deleted_at is null
    group by all
),

stg_ops_process_changelog as (
    select *
    from {{ ref('stg_google_sheets_deel__ops_process_changelog') }}
    where sla_target_seconds is not null
),

gsc_payslips as (
    select distinct
        payslip.payslip_id::string as task_id,
        'payslip_id' as task_id_type,
        'Global Service Center' as team,
        'Payroll Operations' as operational_unit,
        'payslips' as task_type,
        payslip.contract_type_main as task_subtype,
        payslip.manual_approval_sla_start_at as started_at,
        iff(was_fully_ai_handled, payslip.last_bot_approval_at, payslip.last_manual_approval_at) as completed_at,
        last_approver_user_id as assignee_id,
        datediff(second, started_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('started_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds,
        null as sla_target_at,
        country_code,
        was_ai_involved,
        was_fully_ai_handled
    from int_payslip_enriched as payslip
    where
        started_at is not null
),

payroll_payslips_published as (
        select distinct
        payslip.payslip_id::string as task_id,
        'payslip_id' as task_id_type,
        'Payroll Operations' as team,
        'Payroll Operations' as operational_unit,
        'payslips' as task_type,
        payslip.contract_type_main as task_subtype,
        payslip.manual_approval_sla_start_at as started_at,
        payslip.payslip_published_at as completed_at,
        last_approver_user_id as assignee_id,
        datediff(second, started_at, completed_at) as time_to_complete_calendar_seconds,
        {{ datediff_seconds_excluding_weekends('started_at', 'completed_at') }} as time_to_complete_business_seconds,
        time_to_complete_calendar_seconds as processing_time_calendar_seconds,
        time_to_complete_business_seconds as processing_time_business_seconds,
        expected_payslips_published_date::date + interval '86399 second' as sla_target_at, -- this is done to align with the payslips explore where, as long as the payslip is published by the end of the end, it is counted as on time
        country_code,
        was_ai_involved,
        was_fully_ai_handled
    from int_payslip_enriched as payslip
    where
        started_at is not null
        and payslip.payroll_event_type != 'OFFCYCLE'
        and payslip.is_pcc_cycle_deactivated = false
),

unioned_tasks as (
    select *
    from gsc_payslips

    union all

    select *
    from payroll_payslips_published
),

final as (
    select
        -- IDs
        t.task_id,
        t.assignee_id::string as tool_assignee_id,
        t.assignee_id::string as deel_user_assignee_id,

        -- Strings
        'prm_portal' as tool,
        t.task_id_type,
        t.team,
        t.operational_unit,
        t.task_type,
        t.task_subtype,
        null as resolution_time_sla_name,
        iff(sla.sla_target_seconds is not null, 'Manually Set in Google Sheet', null) as processing_time_sla_name,
        null as assignee_email,
        null as tool_status,
        country_code,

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
        sla.sla_target_seconds < iff(sla.is_sla_in_business_hours, processing_time_business_seconds, processing_time_calendar_seconds) as is_processing_time_sla_breached, -- temp until next PR when i update to admin SLAs
        (t.sla_target_at < coalesce(t.completed_at, current_timestamp)) as is_on_time_completion_sla_breached,
        t.was_ai_involved,
        t.was_fully_ai_handled,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['t.task_id', 't.team']) }} as unique_key

    from unioned_tasks as t

    left join stg_ops_process_changelog as sla
        on
            iff(sla.granularity = 'sub_process', t.task_subtype, t.task_type) = sla.process_join_key
            and t.team = sla.team
            and t.started_at between sla.effective_from and sla.effective_to
)

select *
from final

