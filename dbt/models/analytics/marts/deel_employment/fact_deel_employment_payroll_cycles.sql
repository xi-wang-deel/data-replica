-- fact_deel_employment_payroll_cycles.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "deel_employment",
    tags = ["hourly", "product"]
) }}

with calendar as (
    select *
    from {{ ref('int_payroll_calendar_steps_mapped') }}
),

calendar_comparison as (
    select
        payroll_event_id,
        datediff(day, first_payroll_submitted_at, expected_payroll_submission_date) as payroll_submission_datediff,
        datediff(day, first_payroll_approved_at, expected_payroll_approval_date) as payroll_approval_datediff,
        datediff(day, current_date(), expected_payroll_submission_date) as days_till_expected_payroll_submission,
        datediff(day, current_date(), expected_payroll_approval_date) as days_till_expected_payroll_approval
    from calendar
    where payroll_calendar_id is not null
),

final as (
    select
        -- IDs
        calendar.payroll_event_id,
        calendar.payroll_settings_id,
        calendar.payroll_cycle_reference,
        calendar.payroll_schedule_id,
        calendar.payroll_legal_entity_id,
        calendar.icp_id,
        calendar.payroll_calendar_id,


        -- Strings
        calendar.cycle_state,
        calendar.cycle_action_state,
        calendar.cycle_type,
        case
            when calendar_comparison.payroll_submission_datediff = 0
                then 'on_time'
            when calendar_comparison.payroll_submission_datediff > 0
                then 'early'
            when calendar_comparison.payroll_submission_datediff < 0
                then 'late'
            when calendar.expected_payroll_submission_date is null
                then 'missing_calendar'
            when calendar.first_payroll_submitted_at is null
                then
                    case
                        when calendar_comparison.days_till_expected_payroll_submission = 0
                            then 'due_today'
                        when calendar_comparison.days_till_expected_payroll_submission < 0
                            then 'overdue'
                        when calendar_comparison.days_till_expected_payroll_submission > 0
                            then 'due_later'
                    end
        end as payroll_submission_status,

        case
            when calendar_comparison.payroll_approval_datediff = 0
                then 'on_time'
            when calendar_comparison.payroll_approval_datediff > 0
                then 'early'
            when calendar_comparison.payroll_approval_datediff < 0
                then 'late'
            when calendar.expected_payroll_approval_date is null
                then 'missing_calendar'
            when calendar.first_payroll_approved_at is null
                then
                    case
                        when calendar_comparison.days_till_expected_payroll_approval = 0
                            then 'due_today'
                        when calendar_comparison.days_till_expected_payroll_approval < 0
                            then 'overdue'
                        when calendar_comparison.days_till_expected_payroll_approval > 0
                            then 'due_later'
                    end
        end as payroll_approval_status,

        -- Numerics
        calendar_comparison.payroll_submission_datediff,
        calendar_comparison.payroll_approval_datediff,
        calendar_comparison.days_till_expected_payroll_submission,
        calendar_comparison.days_till_expected_payroll_approval,

        -- Booleans
        calendar.is_payroll_entity_setting_active,

        -- Dates
        calendar.cycle_start_date,
        calendar.cycle_end_date,
        calendar.expected_payroll_submission_date,
        calendar.expected_payroll_processing_date,
        calendar.expected_payroll_approval_date,
        calendar.expected_payroll_funding_date,
        calendar.expected_payment_receipt_date,
        calendar.expected_payslips_published_date,
        calendar.expected_pay_date,

        -- Timestamps
        calendar.cycle_lock_at,
        calendar.first_payroll_submitted_at,
        calendar.last_payroll_submitted_at,
        calendar.first_payroll_processed_at,
        calendar.last_payroll_processed_at,
        calendar.first_payroll_approved_at,
        calendar.last_payroll_approved_at,
        calendar.calendar_updated_at

    from calendar
        left join calendar_comparison
            on calendar.payroll_event_id = calendar_comparison.payroll_event_id
)

select *
from final
