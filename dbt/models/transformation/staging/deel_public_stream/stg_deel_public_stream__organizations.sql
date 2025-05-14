-- stg_deel_public_stream__organizations

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as organization_id,

        -- IDs
        total_deposits_paid,
        salesforceleadid,
        hris_contractor_outside_deel_enabled,
        deel_it_agreement_id,
        isshieldprovider,
        creatorid,
        zavvy_company_id,
        hofy_uuid,
        public_id as organization_uuid,

        -- Strings
        "_meta/op" as meta_op,
        headquarters_country,
        extracteddomain,
        extractedname,
        compliance_review,
        approval_status,
        contract_document_renderer_type,
        website_url,
        financial_poc_full_name,
        engage_billing_status,
        deel_it_status,
        financial_poc_email,
        linkedin_url,
        multiple_signatures,
        name,
        logo_url,
        type,
        screening_status,
        extractedlegalcompanyname,
        current_onboarding_status,
        eor_deposit_type,
        preferred_payment_method,
        eor_early_invoice_currency,

        -- Numerics
        count_eor_overdue_invoices,
        eor_early_invoice_disabled_by,
        eor_invoice_due_days,
        eor_deposit_months,
        eor_accrual_months,
        early_invoices_monthly_fraction,
        deel_it_activated_by,
        eor_process_payment_days,
        credit_score_probability,
        total_eor_overdue_invoices_amount,
        credit_score,
        eor_early_invoice_enabled_by,
        early_invoices_issue_day,
        managementfeeusd,

        -- Booleans
        is_legal_entities_calendar_enabled,
        ea_redlining_allowed,
        hold_counter_signature_last_date,
        isexemptfromdeposit,
        eor_amendments_v_2_enabled_old,
        is_blocked,
        skip_adjustments_upfront_payment,
        contractor_can_mark_milestones_as_complete,
        offboarding_fee_waived,
        is_insights_enabled,
        is_deel_admin_login_enabled,
        cor_skip_mandatory_docs,
        hris_demographic_sexual_orientation_enabled,
        hris_demographic_veteran_status_enabled,
        should_sign_ds_addendum,
        engage_enabled_old,
        hris_enabled,
        is_contractor_payout_blocked,
        global_payroll_enabled,
        hris_demographic_gender_enabled,
        hris_demographic_pronouns_enabled,
        is_early_invoice_in_contract_currency,
        ea_review_default,
        contractorcanaddmilestones,
        is_sow_without_signature_enabled,
        is_deposit_refund_blocked,
        skip_sensitive_severance_deposit,
        credit_score_prediction,
        is_eor_fee_invoice_in_contract_currency_enabled,
        skip_severance_deposit,
        is_api_enabled,
        hris_demographic_disability_status_enabled,
        hris_direct_employee_payroll_data_enabled,
        terminate_abandoned_contracts,
        setup_fee_waived,
        opted_out_formation_date,
        is_eor_early_invoice_enabled,
        canskipdeposit,
        hris_demographic_neurodiversity_enabled,
        skipwithdrawalfees,
        has_peo_entity,
        ea_review_allowed,
        hris_direct_relationship_enabled,
        hris_demographic_religious_beliefs_enabled,
        is_early_invoice_unblocking_employee_onboarding,
        hris_demographic_ethnicity_enabled,
        can_edit_urls,
        nohealthinsurancefee,
        earlyinvoiceprocessing,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        signupdata,
        integration_settings,
        autocomplete_suggestions,


        -- Other
        deel_it_activated_at,
        deletedat,
        hris_access_status_changed_at,
        min_eor_overdue_invoice_due_at,
        white_label_enabled_at,
        flow_published_at,
        eor_early_invoice_enabled_at,
        engage_access_status_changed_at,
        last_onboarding_reminder_check_at,
        eor_early_invoice_disabled_at,
        formation_date,
        is_insights_enabled_updated_at,
        updatedat,
        createdat,
        current_onboarding_status_date,
        max_eor_overdue_invoice_due_at

    from {{ source('deel_public_stream', 'organizations_live') }}
    where meta_op != 'd'
)

select *
from final
