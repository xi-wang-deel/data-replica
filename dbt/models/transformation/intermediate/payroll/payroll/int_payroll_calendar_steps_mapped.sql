-- int_payroll_calendar_steps_mapped.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payroll_event_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with payroll_events as (
    select
        pe.payroll_event_id,
        pe.payroll_calendar_id,
        pe.payroll_settings_id,
        pe.payroll_cycle_reference,
        pe.payroll_schedule_id,
        ps.payroll_legal_entity_id,
        ps.icp_id,
        pe.state as cycle_state,
        pe.action_state as cycle_action_state,
        ps.cycle_type,
        pe.payroll_event_type,
        pe.payroll_payment_method,
        ps.experience_type,
        ps.is_payroll_entity_setting_active,
        ps.is_soft_gp_enabled,
        pe.created_at as payroll_event_created_at,
        pe.cycle_start_date,
        pe.cycle_end_date,
        pe.cycle_lock_at
    from {{ ref('stg_deel_employment__payroll_events') }} as pe
        inner join {{ ref('stg_deel_employment__payroll_settings') }} as ps
            on pe.payroll_settings_id = ps.payroll_settings_id
),

cycle_steps as (
    select *
    from {{ ref('int_payroll_event_steps_mapped') }}
),

payroll_calendar as (
    select *
    from {{ ref('stg_deel_employment__payroll_calendar') }}
),

/*
    CTE to define the first and last date of payslip package.
    GP Embedded payrolls (USP) don't have published_at value in public.payroll_package table and
     it is retrieved from public.payslips table in next cte
 */
payslip_published as (
    select
        payroll_event_external_id,
        min(published_at) as first_payslip_published_at,
        iff(max(published_at) = min(published_at), first_payslip_published_at, max(published_at)) as last_payslip_published_at
    from {{ ref('int_payroll_package_enriched') }}
    where package_type in ('GPPayslips', 'payslips')
    group by payroll_event_external_id
),

/*
    Getting first and last payslip publish timestamp for GP embedded payroll
 */
embedded_payslip_published as (
    select
        payroll_event_external_id,
        min(payslip_published_at) as first_payslip_published_at,
        max(payslip_published_at) as last_payslip_published_at
    from {{ ref('int_payslip_excl_deelers') }}
    where
        has_embedded_payroll_enabled
        and payslip_deleted_at is null
    group by payroll_event_external_id
),

-- CTE to define if payroll event contain some packages uploaded
gp_packages as (
    select
        payroll_event_external_id,
        coalesce(max(package_type = 'liabilityPayment'), false) as is_liability_payment_uploaded,
        coalesce(max(package_type = 'salaryPayments'), false) as is_salary_payment_uploaded,
        coalesce(max(package_type = 'generalLedger'), false) as is_gl_report_uploaded,
        coalesce(max(package_type = 'gpGeneralLedger'), false) as is_gpgl_report_uploaded,
        coalesce(max(package_type = 'liabilities'), false) as is_liabilities_report_uploaded,
        coalesce(max(package_type = 'deelLiabilitiesReport'), false) as is_deel_liabilities_report_uploaded,
        coalesce(max(package_type = 'G2N'), false) as is_g2n_report_uploaded
    from {{ ref('int_payroll_package_enriched') }}
    group by payroll_event_external_id
),

payout_packages as (
    select
        payroll_event_id,
        max(updated_at) as payment_receipt_date
    from {{ ref('stg_deel_employment__payout_packages') }}
    where
        is_completed = true
        and status = 'COMPLETED'
        and deleted_at is null
        and payout_type in ('EOR_SALARY', 'GP_SALARY')
    group by payroll_event_id
),

final as (
    select
        -- IDs
        payroll_events.payroll_event_id,
        payroll_events.payroll_settings_id,
        payroll_events.payroll_cycle_reference,
        payroll_events.payroll_schedule_id,
        payroll_events.payroll_legal_entity_id,
        payroll_events.icp_id,
        payroll_calendar.payroll_calendar_id,


        -- Strings
        payroll_events.cycle_state,
        payroll_events.cycle_action_state,
        payroll_events.cycle_type,
        payroll_events.payroll_event_type,
        payroll_events.experience_type,
        payroll_events.payroll_payment_method,

        -- Numerics
        -- Booleans
        payroll_events.is_payroll_entity_setting_active,
        gp_packages.is_liability_payment_uploaded,
        gp_packages.is_salary_payment_uploaded,
        gp_packages.is_gl_report_uploaded,
        gp_packages.is_gpgl_report_uploaded,
        gp_packages.is_liabilities_report_uploaded,
        gp_packages.is_deel_liabilities_report_uploaded,
        gp_packages.is_g2n_report_uploaded,
        payroll_events.is_soft_gp_enabled,
        coalesce(
            payroll_events.payroll_event_type = 'PARALLEL'
            and row_number()
                over (
                    partition by payroll_events.payroll_legal_entity_id, payroll_events.payroll_event_type
                    order by payroll_events.payroll_event_created_at asc
                )
            = 1,
            false
        ) as is_first_parallel_cycle,
        coalesce(
            payroll_events.payroll_event_type = 'REGULAR'
            and row_number()
                over (
                    partition by payroll_events.payroll_legal_entity_id, payroll_events.payroll_event_type
                    order by payroll_events.payroll_event_created_at asc
                )
            = 1,
            false
        ) as is_first_regular_cycle,

        -- Dates
        payroll_events.cycle_start_date,
        payroll_events.cycle_end_date,
        payroll_calendar.payroll_submission_date as expected_payroll_submission_date,
        payroll_calendar.payroll_processing_date as expected_payroll_publishing_date,
        payroll_calendar.payroll_approval_date as expected_payroll_approval_date,
        payroll_calendar.payroll_funding_date as expected_payroll_funding_date,
        payroll_calendar.payment_receipt_date as expected_payment_receipt_date,
        payroll_calendar.payslips_published_date as expected_payslips_published_date,
        payroll_calendar.pay_date as expected_pay_date,
        payroll_calendar.cycle_start_date as calendar_cycle_start_date,

        -- Timestamps
        payroll_events.payroll_event_created_at,
        payroll_events.cycle_lock_at,
        cycle_steps.first_payroll_submitted_at,
        cycle_steps.last_payroll_submitted_at,
        cycle_steps.first_payroll_prm_uploaded_at,
        cycle_steps.last_payroll_prm_uploaded_at,
        cycle_steps.first_payroll_published_at,
        cycle_steps.last_payroll_published_at,
        cycle_steps.first_payroll_approved_at,
        cycle_steps.last_payroll_approved_at,
        cycle_steps.first_payroll_mark_paid_at,
        cycle_steps.last_payroll_mark_paid_at,
        cycle_steps.first_payroll_mark_completed_at,
        cycle_steps.last_payroll_mark_completed_at,
        cycle_steps.first_payroll_reverted_at,
        cycle_steps.last_payroll_reverted_at,
        cycle_steps.first_payroll_rejected_at,
        cycle_steps.last_payroll_rejected_at,
        payout_packages.payment_receipt_date,
        payroll_calendar.updated_at as calendar_updated_at,
        /* GP embedded payroll should get payslip publishing date from public.payslip table */
        coalesce(epp.first_payslip_published_at, payslip_published.first_payslip_published_at) as first_payslip_published_at,
        coalesce(epp.last_payslip_published_at, payslip_published.last_payslip_published_at) as last_payslip_published_at

    from payroll_events
        left join payroll_calendar
            on payroll_events.payroll_calendar_id = payroll_calendar.payroll_calendar_id
        left join cycle_steps
            on payroll_events.payroll_event_id = cycle_steps.payroll_event_id
        left join payslip_published
            on payroll_events.payroll_event_id = payslip_published.payroll_event_external_id
        left join embedded_payslip_published as epp
            on payroll_events.payroll_event_id = epp.payroll_event_external_id
        left join gp_packages
            on payroll_events.payroll_event_id = gp_packages.payroll_event_external_id
        left join payout_packages
            on payroll_events.payroll_event_id = payout_packages.payroll_event_id
)

select *
from final
