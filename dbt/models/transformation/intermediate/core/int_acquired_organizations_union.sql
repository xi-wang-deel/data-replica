-- int_acquired_organizations_union

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly'],
) }}

with hofy_orgs as (

    select
        organization_id,
        name,
        extracted_domain,
        created_at
    from {{ ref('base_hofy_organizations') }}
    where match_type = 'unmatched'

),

deel_orgs as (

    select
        organization_id,
        organization_uuid,
        creator_profile_id,
        name,
        extracted_legal_company_name as legal_company_name,
        replace(
            replace(
                coalesce(extracted_legal_company_name, name), ',', ''
            ),
            '.',
            ''
        ) as legal_company_name_clean,
        extracted_domain as domain,
        type,
        financial_poc_full_name,
        financial_poc_email,
        eor_early_invoice_currency,
        screening_status,
        count_eor_overdue_invoices,
        total_eor_overdue_invoices_amount,
        has_early_invoice_processing,
        is_ea_redlining_allowed,
        is_ea_review_allowed,
        ea_review_default_value,
        is_eor_amendments_v2_enabled,
        deel_hr_enabled,
        has_api_enabled,
        engage_billing_status,
        deel_hr_access_status_changed_at,
        is_offboarding_fee_waived,
        has_insights_enabled,
        is_eor_early_invoice_enabled,
        is_hris_gender_field_enabled,
        is_hris_ethnicity_field_enabled,
        is_hris_neurodiversity_field_enabled,
        is_hris_pronouns_field_enabled,
        is_hris_sexual_orientation_field_enabled,
        is_hris_religious_beliefs_field_enabled,
        is_hris_veteran_status_field_enabled,
        is_hris_disability_status_field_enabled,
        is_hris_direct_employee_payroll_data_collection_enabled,
        is_whitelabel_enabled,
        coalesce(is_contractor_payout_blocked, false) as is_contractor_payout_blocked,
        coalesce(is_deposit_refund_blocked, false) as is_deposit_refund_blocked,
        coalesce(is_blocked, false) as is_blocked,
        credit_score,
        coalesce(credit_score_prediction, false) as credit_score_prediction,
        coalesce(credit_score_probability, false) as credit_score_probability,
        max_eor_overdue_invoice_due_at,
        min_eor_overdue_invoice_due_at,
        whitelabel_enabled_at,
        eor_early_invoice_enabled_at,
        created_at,
        insights_enabled_at
    from
        {{ ref('stg_deel_public__organizations') }}

),

final as (

    select
        organization_id,
        null as organization_uuid,
        null as creator_profile_id,
        name,
        name as legal_company_name,
        name as legal_company_name_clean,
        extracted_domain as domain,
        null as type,
        null as financial_poc_full_name,
        null as financial_poc_email,
        null as eor_early_invoice_currency,
        null as screening_status,
        null as count_eor_overdue_invoices,
        null as total_eor_overdue_invoices_amount,
        null as has_early_invoice_processing,
        null as is_ea_redlining_allowed,
        null as is_ea_review_allowed,
        null as ea_review_default_value,
        null as is_eor_amendments_v2_enabled,
        null as deel_hr_enabled,
        true as is_deel_it_enabled,
        null as has_api_enabled,
        null as engage_billing_status,
        null as deel_hr_access_status_changed_at,
        null as is_offboarding_fee_waived,
        null as has_insights_enabled,
        null as is_eor_early_invoice_enabled,
        null as is_hris_gender_field_enabled,
        null as is_hris_ethnicity_field_enabled,
        null as is_hris_neurodiversity_field_enabled,
        null as is_hris_pronouns_field_enabled,
        null as is_hris_sexual_orientation_field_enabled,
        null as is_hris_religious_beliefs_field_enabled,
        null as is_hris_veteran_status_field_enabled,
        null as is_hris_disability_status_field_enabled,
        null as is_hris_direct_employee_payroll_data_collection_enabled,
        null as is_whitelabel_enabled,
        null as is_contractor_payout_blocked,
        null as is_deposit_refund_blocked,
        null as is_blocked,
        null as credit_score,
        null as credit_score_prediction,
        null as credit_score_probability,
        null as max_eor_overdue_invoice_due_at,
        null as min_eor_overdue_invoice_due_at,
        null as whitelabel_enabled_at,
        null as eor_early_invoice_enabled_at,
        to_timestamp_tz(created_at) as created_at,
        null as insights_enabled_at
    from hofy_orgs

    union all

    select
        organization_id,
        organization_uuid,
        creator_profile_id,
        name,
        legal_company_name,
        legal_company_name_clean,
        domain,
        type,
        financial_poc_full_name,
        financial_poc_email,
        eor_early_invoice_currency,
        screening_status,
        count_eor_overdue_invoices,
        total_eor_overdue_invoices_amount,
        has_early_invoice_processing,
        is_ea_redlining_allowed,
        is_ea_review_allowed,
        ea_review_default_value,
        is_eor_amendments_v2_enabled,
        deel_hr_enabled,
        false as is_deel_it_enabled,
        has_api_enabled,
        engage_billing_status,
        deel_hr_access_status_changed_at,
        is_offboarding_fee_waived,
        has_insights_enabled,
        is_eor_early_invoice_enabled,
        is_hris_gender_field_enabled,
        is_hris_ethnicity_field_enabled,
        is_hris_neurodiversity_field_enabled,
        is_hris_pronouns_field_enabled,
        is_hris_sexual_orientation_field_enabled,
        is_hris_religious_beliefs_field_enabled,
        is_hris_veteran_status_field_enabled,
        is_hris_disability_status_field_enabled,
        is_hris_direct_employee_payroll_data_collection_enabled,
        is_whitelabel_enabled,
        is_contractor_payout_blocked,
        is_deposit_refund_blocked,
        is_blocked,
        credit_score,
        credit_score_prediction,
        credit_score_probability,
        max_eor_overdue_invoice_due_at,
        min_eor_overdue_invoice_due_at,
        whitelabel_enabled_at,
        eor_early_invoice_enabled_at,
        created_at,
        insights_enabled_at
    from deel_orgs

)

select * from final
