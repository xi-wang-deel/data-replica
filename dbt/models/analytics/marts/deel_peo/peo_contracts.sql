-- peo_contracts.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_peo',
    unique_key = 'deel_contract_id',
    tags = ['hourly'],
  )
}}

with final as (
    select

        -- IDs
        deel_contract_id,
        deel_address_id,
        deel_contract_oid,
        prism_client_id,
        prism_employee_id,
        peo_employee_profile_id,
        organization_id,

        -- Strings
        i9_alien_registration_number,
        i94_admission_number,
        i9_foreign_passport_number,
        i9_passport_issuing_country,
        citizen_status,
        fed_file_status,
        employee_status_code,
        employee_type_code,
        benefits_group,
        pay_rate,
        pay_period,
        pay_method,
        work_state_file_status,
        home_state_file_status,
        prism_contract_status,
        job_code,
        gender,
        marital_status,
        work_location_code,
        state_code,
        zip_code,
        address,
        city,
        ssn,
        first_name,
        last_name,
        pay_group,
        country,
        state,
        admin_dash_link,
        admin_contract_status,
        job_title,
        employee_email,
        invited_email,
        client_name,

        employee_emergency_contact_phone,
        employee_emergency_contact_name,
        employee_emergency_contact_relationship,
        employee_emergency_contact_email,
        employee_ethnicity,
        employee_disability,
        employee_veteran_status,
        employee_union_status,

        i9_section1_status,
        i9_section2_status,
        i9_representative_name,
        i9_representative_business_name,

        additional_details_status,
        bank_details_status,

        mandatory_compliance_documents_submitted_vs_required,
        mandatory_compliance_documents_submitted_vs_required_within_30_days,
        mandatory_compliance_documents_submitted_vs_required_before_start,
        required_compliance_documents_titles,
        submitted_compliance_documents_titles,
        missing_compliance_documents_titles,
        missing_compliance_documents_titles_required_before_start,

        legal_company_name_clean,

        poc_profile_id,
        poc_email,
        poc_first_name,
        poc_last_name,
        poc_phone_number,

        previous_address,

        -- Numerics

        -- Booleans
        is_employee_profile_created,
        is_prism_employee_profile_created,
        is_prism_client_profile_created,
        is_active,
        is_client_active,
        has_accepted_electronic_consent_fill,
        is_waiting_for_ssn,

        is_employee_invited_to_deel,
        has_additional_details_submitted,
        has_bank_details_submitted,

        has_all_mandatory_compliance_documents_submitted,
        has_all_mandatory_compliance_documents_required_within_30_days,
        has_all_mandatory_compliance_documents_required_before_start,
        has_w4_submitted,

        has_i9_section1_submitted,
        has_i9_section2_representative_elected,
        has_i9_section2_submitted_by_representative,

        has_wse_notice_of_peo_relationship,
        has_arbitration_agreement_completed,
        has_employee_communication_consent_completed,

        -- Dates
        birth_date,
        peo_start_date,
        orig_hire_date,
        last_hire_date,
        i9_alien_registration_expiration_date,

        -- Timestamps
        created_at,
        updated_at,
        employee_profile_created_at,
        activated_at,
        deactivated_at,
        client_activated_at,
        client_deactivated_at,
        i9_section_1_approved_at,
        i9_section_1_rejected_at,
        address_updated_at,

        employee_accepted_electronic_consent_fill_at,
        employee_acknowledged_wse_notice_at,

        i9section2_updated_at,
        timestamp_all_mandatory_compliance_documents_submitted

    from {{ ref('int_peo_contracts') }}
)

select *
from final
