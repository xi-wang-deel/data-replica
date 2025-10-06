-- stg_deel_public__eor_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as eor_contract_id,
        contractid as contract_id, -- contractor?
        employeecontractid as employee_contract_id,
        employeeid as employee_profile_id,
        eorid as eor_id,
        healthplanid as health_plan_id,
        refundmethodid as refund_client_method_id,
        resignationlettertemplateid as resignation_letter_template_id,
        ea_template_instance_id,
        offer_letter_id,

        quoterequestedat::timestamp_tz as quote_requested_at,
        quoterespondedat::timestamp_tz as quote_responded_at,
        reject_reason as quote_rejection_reason,
        ea_review_enabled as is_ea_review_enabled,
        ea_client_reviewed_at::timestamp_tz as ea_client_reviewed_at,
        ea_request_changes_reason,
        startdate::timestamp_tz as start_date,
        seniority_date::date as seniority_date,

        exclusivityend::timestamp_tz as exclusivity_end,
        employmentcountry as employment_country,
        employmentstate as employment_state,
        try_to_number(firstmonthemployercost::varchar) as first_month_employer_cost,
        try_to_number(firstmonthsalary::varchar) as first_month_salary,
        try_to_number(signingbonus::varchar) as signing_bonus,
        try_to_number(depositmonths::varchar) as deposit_months,

        registered_by_icp,
        expected_registration_date,
        registered_by_icp_at::timestamp_tz as registered_by_icp_at,
        country_data_version_id,

        is_foreign_currency_contract as is_fx_contract,
        workvisa as has_work_visa,
        was_migrated_to_gp,
        is_auto_quote_validation_passed,
        quote,
        quotestartdate::timestamp_tz as quote_start_date,
        parse_json(signfees) as sign_fees,
        endingtype as ending_type,
        parse_json(endingadditionalinfo) as ending_additional_info,
        endingapprovalstatus as ending_approval_status,
        endingapprovedat::timestamp_tz as ending_approved_at,
        enddateconfirmedat::timestamp_tz as end_date_confirmed_at,
        endingdocumentsconfirmedat::timestamp_tz as ending_documents_confirmed_at,
        endingfinalpaymentconfirmedat::timestamp_tz as ending_final_payment_confirmed_at,
        completedonboarding as completed_onboarding,
        payrolleligible as payroll_eligible,
        resignationletterattachment as resignation_letteratt_achment,
        resignationlettersignedat::timestamp_tz as resignation_letter_signed_at,
        resignationlettersignature as resignation_letter_signature,
        null::varchar as proof_of_work_status,
        null::timestamp_tz as proof_of_work_expiration_date,
        parse_json(data) as data,
        cancellation_reason,
        cancellation_message,
        origin,
        is_employee_onboarding_delayed,
        is_early_invoice_enabled,
        is_consultant_contract,

        work_arrangement,
        work_arrangement_description,

        --Health insurance enrollment dimensions
        null::number as health_allowance,
        null::varchar as health_insurance_plan_status,
        null::number as health_insurance_amount_paid,
        null::number as number_of_dependents_on_plan,
        null::timestamp_tz as health_insurance_update_at,
        null::number as employee_selected_health_plan_id,
        null::varchar as health_insurance_registration_number,
        null::variant as health_settings,
        null::varchar as health_insurance_offer_status,
        null::number as health_allowance_realized,
        null::number as health_insurance_amount_realized,
        null::timestamp_tz as health_insurance_last_ingest_at,
        employeeagreementsentat as employee_agreement_sent_at,

        iff(was_migrated_to_gp = true, coalesce(migrated_at::timestamp_tz, updatedat::timestamp_tz), null) as migrated_to_gp_at,
        resubmitted_at::timestamp_tz as resubmitted_at,
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        refunded_off_platform_at::timestamp_tz as refunded_off_platform_at

    from {{ source('deel_public_stream', 'eorcontracts') }}
    where "_meta/op" != 'd'
)

select *
from final
