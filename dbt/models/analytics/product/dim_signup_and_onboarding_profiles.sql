-- dim_signup_and_onboarding_profiles
-- WIP

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    unique_key = ['profile_id'],
    tags = ["hourly", "product"]
) }}

with final as (
    select
        pivoted.profile_id,
        pivoted.add_bank_details,
        pivoted.additional_details,
        pivoted.bank_details,
        pivoted.company_address_updated,
        pivoted.company_created,
        pivoted.compliance_docs,
        pivoted.configure_your_organization,
        pivoted.create_a_contract,
        pivoted.create_employee_account,
        pivoted.create_time_off_policy,
        pivoted.days_start_to_finish,
        pivoted.first_legal_entity_address_updated,
        pivoted.first_legal_entity_created,
        pivoted.first_team_created,
        pivoted.onboarding_completed,
        pivoted.payroll_additional_info,
        pivoted.payroll_and_compliance_info,
        pivoted.personal_address_updated,
        pivoted.personal_details_completed,
        pivoted.personal_general_updated,
        pivoted.profile_completed,
        pivoted.profile_type_chosen,
        pivoted.provide_your_company_details,
        pivoted.set_a_withdrawal_method,
        pivoted.set_up_a_payment_method,
        pivoted.sexual_harassment_training,
        pivoted.sign_your_agreement,
        pivoted.sign_your_contract,
        pivoted.submit_additional_details,
        pivoted.sync_employee_and_job_information,
        pivoted.upload_compliance_documents,
        pivoted.user_registered,
        pivoted.user_verified,
        pivoted.verify_your_identity,
        pivoted.verify_your_shareholders,
        pivoted.visa_assessment_information,
        pivoted.visa_assessment_information_additional_questions,
        invoices.type as profile_type,
        invoices.first_invoice_paid_at,
        contracts.effective_date::timestamp_ntz as first_contract_effective_date,
        contracts.client_signed_at as first_contract_client_signed_at,
        contracts.contractor_signed_at as first_contract_contractor_signed_at,
        contracts.contract_created_at as first_contract_created_at,
        contracts.updated_at as first_contract_updated_at,
        contracts.status as first_contract_status
    from {{ ref("int_signup_and_onboarding_pivoted") }} as pivoted
        left join {{ ref("int_signup_and_onboarding_invoices") }} as invoices
            on pivoted.profile_id = invoices.profile_id
        left join {{ ref("int_signup_and_onboarding_contracts") }} as contracts
            on pivoted.profile_id = contracts.profile_id

)

select * from final
