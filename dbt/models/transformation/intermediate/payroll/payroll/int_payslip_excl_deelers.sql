-- int_payslip_excl_deelers.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payslip_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

/*
    - This is the payslip model to be referenced in all downstream payslip models,
        except by few use cases that need to query full volume of payslips,
        including the ones related to deel internal contracts;
    - This model contains deleted payslip records since they are used for downstream metrics;
 */

with final as (
    select
        -- IDs
        payslip_id,
        contract_id,
        contract_oid,
        eor_contract_id,
        payroll_package_id,
        payroll_event_external_id,
        employee_profile_id,
        rejected_by_user_id,
        uploader_user_id,
        global_payroll_details_id,
        publisher_user_id,
        first_approver_user_id,
        last_approver_user_id,

        -- Strings
        contract_type_main,
        worker_email,
        payroll_event_type,
        filename,
        payslip_status,
        payslip_publishing_status,
        publisher_user_email,
        uploader_user_email,
        rejector_user_email,
        list_approver_user_email,
        rejected_reason,
        ai_approval_matched_on,
        first_approver_user_email,
        last_approver_user_email,
        payslip_publish_mode,

        -- Numerics
        net_pay,
        count_payslip_approver,
        days_till_expected_payslip_publishing,
        payslip_publishing_datediff,

        /* Payslip Approval SLA fields */
        client_to_manual_approval_hourdiff,
        upload_to_manual_approval_hourdiff,
        manual_approval_payslip_hours,

        -- Booleans
        is_api_integration,
        has_embedded_payroll_enabled,
        is_payslip_ai_validated,
        is_gross_amount_matched,
        is_net_payment_matched,
        is_pay_cycle_matched,

        -- Dates
        expected_payslips_published_date,
        cycle_start_date,
        cycle_end_date,
        from_date,
        to_date,

        -- Timestamps
        manual_approval_sla_start_at, -- timestamp to indicate the timestamp when the manual approval SLA started, taking bespoke GP logic into account
        first_bot_approval_at,
        first_manual_approval_at,
        last_bot_approval_at,
        last_manual_approval_at,
        first_approval_at,
        last_approval_at,
        payslip_created_at,
        payslip_rejected_at,
        payslip_uploaded_at,
        payslip_published_at,
        payslip_updated_at,
        payslip_deleted_at

    from {{ ref('int_payslip_enriched') }}
    -- condition to remove payslips of deel internal contracts
    where is_deel_internal_worker = false
)

select *
from final
