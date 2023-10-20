-- fact_gp_payroll_cycles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with gp_calendar as (
    select *
    from {{ ref('int_payroll_calendar_steps_mapped') }}
    where experience_type = 'GP'
),

calendar_comparison as (
    select
        payroll_event_id,
        datediff(day, first_payroll_submitted_at, expected_payroll_submission_date) as payroll_submission_datediff,
        datediff(day, first_payroll_published_at, expected_payroll_publishing_date) as payroll_publishing_datediff,
        datediff(day, first_payroll_approved_at, expected_payroll_approval_date) as payroll_approval_datediff,
        datediff(day, first_payslip_published_at, expected_payslips_published_date) as payslip_published_datediff,
        datediff(day, current_date(), expected_payroll_submission_date) as days_till_expected_payroll_submission,
        datediff(day, current_date(), expected_payroll_publishing_date) as days_till_expected_payroll_publishing,
        datediff(day, current_date(), expected_payroll_approval_date) as days_till_expected_payroll_approval,
        datediff(day, current_date(), expected_payslips_published_date) as days_till_expected_payslip_published,
        datediff(hour, first_payroll_submitted_at, first_payroll_prm_uploaded_at) as hours_between_submitted_to_prm_uploaded,
        datediff(hour, first_payroll_prm_uploaded_at, first_payroll_published_at) as hours_between_prm_uploaded_to_published,
        datediff(hour, first_payroll_published_at, first_payroll_approved_at) as hours_between_published_to_approved
    from gp_calendar
),

final as (
    select
        -- IDs
        gp_calendar.payroll_event_id,
        gp_calendar.payroll_settings_id,
        gp_calendar.payroll_schedule_id,
        gp_calendar.payroll_legal_entity_id,
        gp_calendar.icp_id,
        gp_calendar.payroll_calendar_id,


        -- Strings
        gp_calendar.payroll_cycle_reference,
        gp_calendar.cycle_state,
        gp_calendar.cycle_action_state,
        gp_calendar.cycle_type,
        gp_calendar.payroll_event_type,
        case
            when calendar_comparison.payroll_submission_datediff = 0
                then 'on_time'
            when calendar_comparison.payroll_submission_datediff > 0
                then 'early'
            when calendar_comparison.payroll_submission_datediff < 0
                then 'late'
            when gp_calendar.expected_payroll_submission_date is null
                then 'missing_calendar'
            when gp_calendar.first_payroll_submitted_at is null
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
            when calendar_comparison.payroll_publishing_datediff = 0
                then 'on_time'
            when calendar_comparison.payroll_publishing_datediff > 0
                then 'early'
            when calendar_comparison.payroll_publishing_datediff < 0
                then 'late'
            when gp_calendar.expected_payroll_publishing_date is null
                then 'missing_calendar'
            when gp_calendar.first_payroll_published_at is null
                then
                    case
                        when calendar_comparison.days_till_expected_payroll_publishing = 0
                            then 'due_today'
                        when calendar_comparison.days_till_expected_payroll_publishing < 0
                            then 'overdue'
                        when calendar_comparison.days_till_expected_payroll_publishing > 0
                            then 'due_later'
                    end
        end as payroll_publishing_status,

        case
            when calendar_comparison.payroll_approval_datediff = 0
                then 'on_time'
            when calendar_comparison.payroll_approval_datediff > 0
                then 'early'
            when calendar_comparison.payroll_approval_datediff < 0
                then 'late'
            when gp_calendar.expected_payroll_approval_date is null
                then 'missing_calendar'
            when gp_calendar.first_payroll_approved_at is null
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

        case
            when calendar_comparison.payslip_published_datediff = 0
                then 'on_time'
            when calendar_comparison.payslip_published_datediff > 0
                then 'early'
            when calendar_comparison.payslip_published_datediff < 0
                then 'late'
            when calendar_comparison.days_till_expected_payslip_published is null
                then 'missing_calendar'
            when gp_calendar.first_payslip_published_at is null
                then
                    case
                        when calendar_comparison.days_till_expected_payslip_published = 0
                            then 'due_today'
                        when calendar_comparison.days_till_expected_payslip_published < 0
                            then 'overdue'
                        when calendar_comparison.days_till_expected_payslip_published > 0
                            then 'due_later'
                    end
        end as payslip_publishing_status,

        -- Numerics
        calendar_comparison.payroll_submission_datediff,
        calendar_comparison.payroll_publishing_datediff,
        calendar_comparison.payroll_approval_datediff,
        calendar_comparison.payslip_published_datediff,
        calendar_comparison.days_till_expected_payroll_submission,
        calendar_comparison.days_till_expected_payroll_publishing,
        calendar_comparison.days_till_expected_payroll_approval,
        calendar_comparison.days_till_expected_payslip_published,
        calendar_comparison.hours_between_submitted_to_prm_uploaded,
        calendar_comparison.hours_between_prm_uploaded_to_published,
        calendar_comparison.hours_between_published_to_approved,

        -- Booleans
        gp_calendar.is_payroll_entity_setting_active,
        gp_calendar.is_liability_payment_uploaded,
        gp_calendar.is_salary_payment_uploaded,
        gp_calendar.is_gl_report_uploaded,
        gp_calendar.is_liabilities_report_uploaded,
        gp_calendar.is_g2n_report_uploaded,
        gp_calendar.is_soft_gp_enabled,

        -- Dates
        gp_calendar.cycle_start_date,
        gp_calendar.cycle_end_date,
        gp_calendar.expected_payroll_submission_date,
        gp_calendar.expected_payroll_publishing_date,
        gp_calendar.expected_payroll_approval_date,
        gp_calendar.expected_payroll_funding_date,
        gp_calendar.expected_payment_receipt_date,
        gp_calendar.expected_payslips_published_date,
        gp_calendar.expected_pay_date,

        -- Timestamps
        gp_calendar.payroll_event_created_at,
        gp_calendar.cycle_lock_at,
        gp_calendar.first_payroll_submitted_at,
        gp_calendar.last_payroll_submitted_at,
        gp_calendar.first_payroll_prm_uploaded_at,
        gp_calendar.last_payroll_prm_uploaded_at,
        gp_calendar.first_payroll_published_at,
        gp_calendar.last_payroll_published_at,
        gp_calendar.first_payroll_approved_at,
        gp_calendar.last_payroll_approved_at,
        gp_calendar.calendar_updated_at,
        gp_calendar.first_payslip_published_at,
        gp_calendar.last_payslip_published_at

    from gp_calendar
        left join calendar_comparison
            on gp_calendar.payroll_event_id = calendar_comparison.payroll_event_id
)

select *
from final
