--stg_deel_public_eor__eor_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        eor_contract_id,
        contract_id,
        employee_contract_id,
        employee_profile_id,
        eor_id,
        health_plan_id,
        refund_client_method_id,
        resignation_letter_template_id,

        quote_requested_at,
        quote_responded_at,
        start_date,

        exclusivity_end,
        employment_country,
        employment_state,
        first_month_employer_cost,
        first_month_salary,
        signing_bonus,
        deposit_months,

        registered_by_icp,
        expected_registration_date,
        registered_by_icp_at,
        country_data_version_id,

        has_work_visa,
        was_migrated_to_gp,
        quote,
        quote_start_date,
        sign_fees,
        ending_type,
        ending_additional_info,
        ending_approval_status,
        ending_approved_at,
        end_date_confirmed_at,
        ending_documents_confirmed_at,
        ending_final_payment_confirmed_at,
        completed_onboarding,
        payroll_eligible,
        resignation_letteratt_achment,
        resignation_letter_signed_at,
        resignation_letter_signature,
        proof_of_work_status,
        proof_of_work_expiration_date,
        data,

        --Health insurance enrollment dimensions
        health_allowance,
        health_insurance_plan_status,
        health_insurance_amount_paid,
        number_of_dependents_on_plan,
        health_insurance_update_at,
        employee_selected_health_plan_id,
        health_insurance_registration_number,
        health_settings,
        health_insurance_offer_status,
        health_allowance_realized,
        health_insurance_amount_realized,
        health_insurance_last_ingest_at,

        created_at,
        updated_at

    from {{ active_snapshot('eor_contract_snapshot') }}
)

select *
from final
