-- dim_ic_contracts.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['daily']
) }}
-- daily tag for now 

with final as (
    select
        -- IDs
        contract.contract_id,
        contract.contract_oid,
        contract.client_legal_entity_id,
        contract.contract_owning_legal_entity_id,
        contract.creator_profile_id,
        contract.team_id,
        contract.organization_id,
        contract.account_id,
        contract.account_owner_id,
        contract.hris_profile_id,
        contract.hris_profile_oid,
        contract.worker_profile_id,
        contract.worker_user_id,
        contract.client_profile_id,
        contract.client_user_id,
        contract.legal_client_profile_id,
        contract.msa_unique_key,
        contract.msa_contract_id,
        contract.msa_document_id,
        contract.shield_msa_contract_id,
        contract.template_id,
        contract.custom_template_id,
        contract.job_title_id,
        contract.seniority_id,
        contract.termination_id,
        contract.termination_reason_id,
        contract.termination_impact_id,
        contract.signature_request_id,


        -- Contract Core Info (Main information displayed in admin platform)
        contract.contract_type,
        contract.contract_type_group,
        contract.contract_type_main,
        contract.admin_dash_link,
        contract.status,
        contract.is_active_now,
        contract.name, -- as contract_name,
        contract.contract_state,
        contract.contract_country,
        contract.client_legal_entity_country,
        contract.contract_owning_legal_entity_country,
        contract.worker_name,
        contract.worker_signature,
        contract.worker_signed_at,
        contract.client_email,
        contract.client_entity,
        contract.client_organization,
        contract.client_group,
        contract.client_signature,
        contract.client_signed_at,
        contract.contract_creator_email,
        contract.pdf,
        contract.job_title_name,
        contract.seniority_name,
        contract.seniority_level,
        contract.description, -- as scope
        contract.timezone,
        contract.who_reports,
        contract.note,
        contract.ic_special_clause,
        contract.ic_attachment,
        contract.contract_price,
        contract.contract_price_type,
        contract.trial_end_at,
        contract.rate,
        contract.currency,
        contract.scale,
        contract.payment_cycle_scale,
        contract.payment_cycle_status,
        contract.last_status_updated_at,
        contract.created_at,
        contract.created_date_category,
        contract.start_date,
        contract.activated_at,
        contract.deactivated_at,
        contract.expected_end_date, -- as scheduled_termination_date,
        contract.actual_end_date, --as actual_termination_date,
        contract.end_date,

        -- Additional Contract Details
        contract.business_unit,
        contract.primary_product_code,
        contract.i9_sections_1_status,
        contract.i9_sections_2_status,
        contract.contract_fields_skip_reasons,
        contract.hiring_objective,
        contract.hiring_objective_details,
        contract.people_list_status,
        contract.ic_withholding_tax_percentage,
        contract.is_currently_draft,
        contract.is_abandoned_ic_contract,
        contract.is_contract_payable_current_month,
        contract.is_contract_created_via_api,
        contract.was_in_mass_upload,
        contract.has_required_docs,
        contract.is_latest_contract_for_worker,
        contract.is_initiating_contract_of_transition_flow,
        contract.is_created_through_contract_transition_flow,
        contract.is_likely_fake_contract,
        contract.ic_is_w9_tax_form_required,
        contract.ic_has_w9_tax_form_uploaded,
        contract.ic_latest_misclassification_signal_created_at,
        contract.ic_is_paid_outside_of_deel,
        contract.ic_has_misclassification_signal,
        contract.is_contract_misclassification_assesment_eligible,
        contract.ic_is_multirate_active,
        contract.ic_is_used_in_line_item_approval_framework,

        -- Contract Addons/Features
        -- Fields related addons or features that are in contract level and can be added to contract
        contract.is_shielded,
        contract.ic_is_premium_active,
        contract.has_background_check,
        contract.has_benefits,
        contract.has_mobility_management_fee_subscription,
        contract.has_nda_active,
        contract.has_dpa_active,
        contract.has_hofy_active,
        contract.has_provided_equipment_active,
        contract.has_travel_insurance_active,
        contract.has_coworking_accesses_active,
        contract.ic_has_health_insurance,

        -- Multiple signatories feature
        contract.has_multiple_signatories,
        contract.number_of_client_signatures_completed,
        contract.number_of_external_signers,
        contract.days_to_complete_client_signatures,

        -- Contract Milestones
        contract.first_sign,
        contract.time_to_countersign,
        contract.effective_date,
        contract.days_to_effective,
        contract.days_to_effective_bucket,
        contract.invitation_date,
        contract.sign_up_date,
        contract.additional_docs_submitted_date,
        contract.compliance_docs_submitted_date,
        contract.bank_details_completed_date,
        contract.shield_sow_client_signed_at,
        contract.shield_has_early_termination_mta,
        contract.updated_at,

        -- Tags in Admin Platform
        contract.contract_level_tags,
        contract.organization_level_tags,
        contract.profile_level_tags,

        -- Worker Profile Details
        contract.worker_profile_type,
        contract.worker_first_name,
        contract.worker_last_name,
        contract.worker_email,
        contract.worker_citizen_country,
        contract.worker_residential_country,
        contract.worker_tax_residence_country,
        contract.is_working_remotely,
        contract.worker_domain,
        contract.worker_kyc,
        contract.worker_created_at,
        contract.is_worker_invited,
        contract.invited_worker_email,
        contract.worker_email_onboarded_at,
        contract.worker_last_login_at,
        contract.sanctions_screening_status,
        contract.personal_kyc_screening_status,

        -- Client fields
        -- Fields related to the information about the client profile of the contract.
        contract.client_profile_type,
        contract.client_name,
        contract.client_domain,
        contract.client_job_title,
        contract.client_kyc,
        contract.ic_client_invited_at,
        contract.invited_client_email,
        contract.client_created_at,
        contract.client_email_onboarded_at,
        contract.client_last_login_at,

        -- Payments and Invoices
        -- Fields for payments and invoices that the contract have.
        contract.paid_work_last_complete_month_amount_usd,
        contract.has_pending_ws,
        contract.has_work_submitted_payg,
        contract.new_or_renewal_payment,
        contract.first_payment_at,
        contract.last_payment_at,
        contract.next_payment_due_at,
        contract.latest_hourly_report_type,
        contract.latest_hourly_report_status,
        contract.latest_hourly_report_reported_at,

        -- Organizations
        -- Fields related to the organization that the contract is arranged with.
        contract.company_size_segment,
        contract.company_segment,
        contract.industry,
        contract.billing_country_code,
        contract.org_first_payment_date,
        contract.deel_hr_access_status_changed_at,
        contract.time_from_client_entity_to_contract_creation_days,

        -- Employment Terms
        -- Fields related to compensation data of the contract.
        contract.compensation_currency,
        contract.compensation_scale,
        contract.compensation_rate,
        contract.compensation_rate_usd,
        contract.annualized_compensation_estimated,
        contract.annualized_compensation_estimated_usd,
        contract.is_hourly_compensation,
        contract.job_title_clean,
        contract.job_title_clean_grouped, -- field used by AI team
        contract.seniority_level_clean,
        contract.compensation_effective_date,

        -- Salesforce Fields
        -- Fields that are coming from salesforce and related to the contract.
        contract.account_name,
        contract.account_csm_segment,
        contract.cs_customer_tier,
        contract.account_owner_name,
        contract.is_account_owner_active,
        contract.account_owner_products,
        contract.account_owner_manager_id,
        contract.account_owner_manager_name,
        contract.csm_name,
        contract.csm_email,
        contract.csm_manager_name,
        contract.csm_manager_email,
        contract.csm_senior_manager_name,
        contract.csm_senior_manager_email,
        contract.csm_segment,
        contract.csm_title,
        contract.csm_sub_department,

        -- Terminations
        -- Fields related to the termination flow of the contract.
        -- Termination flow is initiated when there is going to be a termination. This are not set from the beginning of contract creation flow.
        contract.termination_reason,
        contract.termination_impact,
        contract.termination_type,
        contract.termination_description,
        contract.hris_termination_status,
        contract.termination_notice_days,
        contract.termination_notice_days_group,
        contract.has_termination_details,
        contract.is_termination_addressable,
        contract.is_termination_executed,
        contract.termination_end_date,
        contract.was_terminated_before_activation,
        contract.termination_desired_end_date,
        contract.termination_created_at,
        contract.termination_updated_at,
        contract.ic_termination_initiated_by_side,
        contract.ic_termination_letter_created_at,
        contract.ic_termination_letter_signed_at,
        contract.ic_termination_letter_client_signed_at,
        contract.ic_termination_letter_worker_signed_at,
        contract.hris_termination_last_date_of_work,
        contract.hris_termination_client_confirmed_at,

        -- MSA Data
        -- Fields related to msa agreement of the contract.
        -- shield_msa for shielded ic, gp_client_agreement for gp, eor_msa for eor and peo_csa for peo contracts.
        contract.msa_type,
        contract.msa_admin_dash_link,
        contract.msa_effective_date,
        contract.msa_deel_signed_at,
        contract.msa_client_signed_at,
        contract.msa_created_at,
        contract.msa_updated_at,

        -- CDD Screenings
        -- Fields that are related to the cdd screening of the contract
        contract.cdd1_status,
        contract.cdd1_screening_number_per_organization,
        contract.cdd1_date_of_screening,
        contract.cdd1_created_at,
        contract.cdd1_updated_at,
        contract.cdd2_status,
        contract.cdd2_created_at,
        contract.cdd2_updated_at,

        -- Visa Data
        -- Fields that explain the migration status of the contractor
        contract.has_work_visa,
        contract.is_visa_sponsored_by_deel,
        contract.case_type_id,
        contract.document_type_id,

        -- Contract Revenue
        -- Fields for revenue gerneated by the contract
        contract.unique_months_generating_revenue,
        contract.avg_monthly_revenue,
        contract.avg_monthly_saas_revenue_last_6_months,
        contract.total_revenue,
        contract.first_revenue_date,

        -- Contract Movements
        -- These fields are only filled if there is a following contract started after the original
        -- contract for the same hris_profile_id
        contract.contract_id_next,
        contract.contract_type_group_next,
        contract.contract_type_main_next,
        contract.days_to_reactivate,
        contract.reactivation_is_within_abs90_days,
        contract.is_activated_before_reactivation,
        contract.deactivated_at_next,
        contract.activated_at_next

    from {{ ref('int_ic_contracts') }} as contract
)

select *
from final
