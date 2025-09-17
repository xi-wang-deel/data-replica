-- int_acquired_organizations_union

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly'],
) }}

with hofy_orgs as (

    select
        organization_id,
        organization_uuid,
        name,
        extracted_domain,
        created_at
    from {{ ref('int_deel_it_hofy_deel_org_mappings') }}
    where match_type = 'unmatched'

),


deel_hofy_orgs as (

    select distinct organization_id
    from {{ ref('int_deel_it_hofy_deel_org_mappings') }}
    where match_type in ('exact', 'partial')

),

deel_orgs as (

    select
        deel_org.organization_id,
        deel_org.organization_uuid,
        deel_org.creator_profile_id,
        deel_org.deel_it_agreement_id,
        deel_org.deel_it_activated_by_id,
        deel_org.name,
        deel_org.deel_it_status,
        deel_org.multiple_signatures,
        deel_org.contract_creation_approval_policy_status,
        deel_org.extracted_legal_company_name as legal_company_name,
        replace(
            replace(
                coalesce(deel_org.extracted_legal_company_name, deel_org.name), ',', ''
            ),
            '.',
            ''
        ) as legal_company_name_clean,
        deel_org.extracted_domain as domain,
        deel_org.type,
        deel_org.compliance_review,
        deel_org.headquarters_country,
        deel_org.financial_poc_full_name,
        deel_org.financial_poc_email,
        deel_org.eor_early_invoice_currency,
        deel_org.screening_status,
        deel_org.count_eor_overdue_invoices,
        deel_org.total_eor_overdue_invoices_amount,
        deel_org.has_early_invoice_processing,
        deel_org.is_ea_redlining_allowed,
        deel_org.is_ea_review_allowed,
        deel_org.ea_review_default_value,
        deel_org.is_eor_amendments_v2_enabled,
        deel_org.deel_hr_enabled,
        deel_org.has_api_enabled,
        deel_org.engage_billing_status,
        deel_org.deel_hr_access_status_changed_at,
        deel_org.is_offboarding_fee_waived,
        deel_org.has_insights_enabled,
        deel_org.is_eor_early_invoice_enabled,
        deel_org.is_hris_gender_field_enabled,
        deel_org.is_hris_ethnicity_field_enabled,
        deel_org.is_hris_neurodiversity_field_enabled,
        deel_org.is_hris_pronouns_field_enabled,
        deel_org.is_hris_sexual_orientation_field_enabled,
        deel_org.is_hris_religious_beliefs_field_enabled,
        deel_org.is_hris_veteran_status_field_enabled,
        deel_org.is_hris_disability_status_field_enabled,
        deel_org.is_hris_direct_employee_payroll_data_collection_enabled,
        deel_org.is_whitelabel_enabled,
        deel_org.is_skip_severance_deposit_enabled,
        deel_org.is_skip_sensitive_severance_deposit_enabled,
        coalesce(deel_org.is_contractor_payout_blocked, false) as is_contractor_payout_blocked,
        coalesce(deel_org.is_deposit_refund_blocked, false) as is_deposit_refund_blocked,
        coalesce(deel_org.is_blocked, false) as is_blocked,
        deel_org.credit_score,
        coalesce(deel_org.credit_score_prediction, false) as credit_score_prediction,
        coalesce(deel_org.credit_score_probability, false) as credit_score_probability,
        deel_org.max_eor_overdue_invoice_due_at,
        deel_org.min_eor_overdue_invoice_due_at,
        deel_org.whitelabel_enabled_at,
        deel_org.eor_early_invoice_enabled_at,
        deel_org.created_at,
        deel_org.insights_enabled_at,
        deel_org.deel_it_activated_at,
        coalesce(lower(deel_org.deel_it_status) = 'enabled', false) or deel_hofy_orgs.organization_id is not null as is_deel_it_enabled
    from
        {{ ref('stg_deel_public__organizations') }} as deel_org
        left join
            deel_hofy_orgs
            on
                deel_org.organization_id = deel_hofy_orgs.organization_id
),

final as (

    select
        organization_id,
        organization_uuid,
        null as creator_profile_id,
        null as deel_it_agreement_id,
        null as deel_it_activated_by_id,
        name,
        null as deel_it_status,
        null as multiple_signatures,
        null as contract_creation_approval_policy_status,
        name as legal_company_name,
        name as legal_company_name_clean,
        extracted_domain as domain,
        null as type,
        null as compliance_review,
        null as headquarters_country,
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
        null as is_skip_severance_deposit_enabled,
        null as is_skip_sensitive_severance_deposit_enabled,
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
        null as insights_enabled_at,
        null as deel_it_activated_at
    from hofy_orgs

    union all

    select
        organization_id,
        organization_uuid,
        creator_profile_id,
        deel_it_agreement_id,
        deel_it_activated_by_id,
        name,
        deel_it_status,
        multiple_signatures,
        contract_creation_approval_policy_status,
        legal_company_name,
        legal_company_name_clean,
        domain,
        type,
        compliance_review,
        headquarters_country,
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
        is_deel_it_enabled,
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
        is_skip_severance_deposit_enabled,
        is_skip_sensitive_severance_deposit_enabled,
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
        insights_enabled_at,
        deel_it_activated_at
    from deel_orgs

)

select * from final
