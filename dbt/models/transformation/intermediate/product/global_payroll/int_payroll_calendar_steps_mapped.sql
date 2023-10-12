-- int_payroll_calendar_steps_mapped.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payroll_event_id',
    schema = 'product',
    tags = ['hourly']
  )
}}

with gp_payroll_events as (
    select *
    from {{ ref('int_gp_payroll_events') }}
),

cycle_steps as (
    select *
    from {{ ref('int_payroll_event_steps_mapped') }}
),

gp_calendar as (
    select *
    from {{ ref('stg_deel_employment__payroll_calendar') }}
),

-- CTE to define the first and last date of payslip package
gp_payslip_published as (
    select
        payroll_event_external_id,
        min(published_at) as first_payslip_published_at,
        iff(max(published_at) = min(published_at), null, max(published_at)) as last_payslip_published_at
    from {{ ref('stg_deel_public__payroll_packages') }}
    where package_type = 'GPPayslips'
    group by 1
),

-- CTE to define if payroll event contain some packages uploaded
gp_packages as (
    select
        payroll_event_external_id,
        coalesce(max(package_type = 'liabilityPayment'), false) as is_liability_payment_uploaded,
        coalesce(max(package_type = 'salaryPayments'), false) as is_salary_payment_uploaded,
        coalesce(max(package_type = 'generalLedger'), false) as is_gl_report_uploaded,
        coalesce(max(package_type = 'liabilities'), false) as is_liabilities_report_uploaded,
        coalesce(max(package_type = 'G2N'), false) as is_g2n_report_uploaded
    from {{ ref('stg_deel_public__payroll_packages') }}
    group by payroll_event_external_id
),

final as (
    select
        -- IDs
        gp_payroll_events.payroll_event_id,
        gp_payroll_events.payroll_settings_id,
        gp_payroll_events.payroll_cycle_reference,
        gp_payroll_events.payroll_schedule_id,
        gp_payroll_events.payroll_legal_entity_id,
        gp_payroll_events.icp_id,
        gp_calendar.payroll_calendar_id,


        -- Strings
        gp_payroll_events.state as cycle_state,
        gp_payroll_events.action_state as cycle_action_state,
        gp_payroll_events.cycle_type,
        gp_payroll_events.payroll_event_type,

        -- Numerics
        -- Booleans
        gp_payroll_events.is_payroll_entity_setting_active,
        gp_packages.is_liability_payment_uploaded,
        gp_packages.is_salary_payment_uploaded,
        gp_packages.is_gl_report_uploaded,
        gp_packages.is_liabilities_report_uploaded,
        gp_packages.is_g2n_report_uploaded,
        gp_payroll_events.is_soft_gp_enabled,

        -- Dates
        gp_payroll_events.cycle_start_date,
        gp_payroll_events.cycle_end_date,
        gp_calendar.payroll_submission_date as expected_payroll_submission_date,
        gp_calendar.payroll_processing_date as expected_payroll_publishing_date,
        gp_calendar.payroll_approval_date as expected_payroll_approval_date,
        gp_calendar.payroll_funding_date as expected_payroll_funding_date,
        gp_calendar.payment_receipt_date as expected_payment_receipt_date,
        gp_calendar.payslips_published_date as expected_payslips_published_date,
        gp_calendar.pay_date as expected_pay_date,

        -- Timestamps
        gp_payroll_events.payroll_event_created_at,
        gp_payroll_events.cycle_lock_at,
        cycle_steps.first_payroll_submitted_at,
        cycle_steps.last_payroll_submitted_at,
        cycle_steps.first_payroll_prm_uploaded_at,
        cycle_steps.last_payroll_prm_uploaded_at,
        cycle_steps.first_payroll_published_at,
        cycle_steps.last_payroll_published_at,
        cycle_steps.first_payroll_approved_at,
        cycle_steps.last_payroll_approved_at,
        gp_calendar.updated_at as calendar_updated_at,
        gp_payslip_published.first_payslip_published_at,
        gp_payslip_published.last_payslip_published_at

    from gp_payroll_events
    left join gp_calendar
        on gp_calendar.payroll_calendar_id = gp_payroll_events.payroll_calendar_id
    left join cycle_steps
        on gp_payroll_events.payroll_event_id = cycle_steps.payroll_event_id
    left join gp_payslip_published
        on gp_payroll_events.payroll_event_id = gp_payslip_published.payroll_event_external_id
    left join gp_packages
        on gp_payroll_events.payroll_event_id = gp_packages.payroll_event_external_id
)

select *
from final
