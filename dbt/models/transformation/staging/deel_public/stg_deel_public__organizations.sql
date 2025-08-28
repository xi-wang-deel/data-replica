-- stg_deel_public__organizations

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as organization_id,
        creatorid as creator_profile_id,
        public_id as organization_uuid,
        deel_it_agreement_id,
        deel_it_activated_by as deel_it_activated_by_id,
        salesforceleadid as salesforce_lead_id,

        -- Strings
        name,
        extractedlegalcompanyname as extracted_legal_company_name,
        replace(
            replace(
                coalesce(extracted_legal_company_name, name), ',', ''
            ),
            '.',
            ''
        ) as legal_company_name_clean,
        extracteddomain as extracted_domain,
        type,
        compliance_review,
        extractedname as extracted_name,
        engage_billing_status,
        financial_poc_full_name,
        financial_poc_email,
        eor_early_invoice_currency,
        screening_status,
        deel_it_status,
        multiple_signatures,
        approval_status as contract_creation_approval_policy_status,
        headquarters_country,
        integration_settings,
        current_onboarding_status,

        -- Numbers
        eor_deposit_months,
        count_eor_overdue_invoices,
        total_eor_overdue_invoices_amount,
        credit_score_probability,
        credit_score,

        -- Booleans
        canskipdeposit as can_skip_deposit,
        earlyinvoiceprocessing as has_early_invoice_processing,
        ea_review_allowed as is_ea_review_allowed,
        ea_review_default as ea_review_default_value,
        eor_amendments_v_2_enabled as is_eor_amendments_v2_enabled,
        ea_redlining_allowed as is_ea_redlining_allowed,
        hris_enabled as deel_hr_enabled,
        hris_access_status_changed_at as deel_hr_access_status_changed_at,
        offboarding_fee_waived as is_offboarding_fee_waived,
        is_insights_enabled as has_insights_enabled,
        is_api_enabled as has_api_enabled,
        is_eor_early_invoice_enabled,
        hris_demographic_gender_enabled as is_hris_gender_field_enabled,
        hris_demographic_ethnicity_enabled as is_hris_ethnicity_field_enabled,
        hris_demographic_neurodiversity_enabled as is_hris_neurodiversity_field_enabled,
        hris_demographic_pronouns_enabled as is_hris_pronouns_field_enabled,
        hris_demographic_sexual_orientation_enabled as is_hris_sexual_orientation_field_enabled,
        hris_demographic_religious_beliefs_enabled as is_hris_religious_beliefs_field_enabled,
        hris_demographic_veteran_status_enabled as is_hris_veteran_status_field_enabled,
        hris_demographic_disability_status_enabled as is_hris_disability_status_field_enabled,
        hris_direct_employee_payroll_data_enabled as is_hris_direct_employee_payroll_data_collection_enabled,
        coalesce(white_label_enabled_at is not null, false) as is_whitelabel_enabled,
        is_early_invoice_in_contract_currency,
        is_contractor_payout_blocked,
        is_deposit_refund_blocked,
        is_blocked,
        credit_score_prediction,
        skip_severance_deposit as is_skip_severance_deposit_enabled,
        skip_sensitive_severance_deposit as is_skip_sensitive_severance_deposit_enabled,

        -- Dates

        -- Timestamps
        deel_it_activated_at,
        max_eor_overdue_invoice_due_at,
        min_eor_overdue_invoice_due_at,
        eor_early_invoice_enabled_at,
        is_insights_enabled_updated_at as insights_enabled_at,
        white_label_enabled_at as whitelabel_enabled_at,
        current_onboarding_status_date as current_onboarding_status_updated_at,
        createdat as created_at,
        updatedat as updated_at
    from {{ source('deel_public', 'organizations') }}
    where
        _fivetran_deleted = false
        and deletedat is null
        and {{ filter_out_test_profile_id('creatorid') }}
        and {{ filter_out_test_org_id('id') }}
        and (is_test = false or is_test is null)


)

select *
from final
