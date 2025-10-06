-- dim_contracts.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Grouping is made according to context except Ids.
        -- Please follow this grouping when adding fields.
        -- IDs
        contracts.contract_id,
        contracts.contract_oid,
        contracts.eor_contract_id,
        contracts.eor_employee_contract_id,
        contracts.eor_employee_contract_oid,
        contracts.eor_id,
        contracts.hris_profile_id,
        contracts.hris_profile_oid,
        contracts.creator_profile_id,
        contracts.worker_profile_id,
        contracts.worker_user_id,
        contracts.worker_country_id,
        contracts.client_profile_id,
        contracts.legal_client_profile_id,
        contracts.client_user_id,
        contracts.client_country_id,
        contracts.client_legal_entity_id,
        contracts.contract_owning_legal_entity_id,
        contracts.organization_id,
        contracts.org_country_id,
        contracts.team_id, -- For EOR type take this info from employee contract
        contracts.eor_team_id,
        contracts.job_title_id,
        contracts.seniority_id,
        contracts.template_id,
        contracts.custom_template_id,
        contracts.termination_id,
        contracts.termination_reason_id,
        contracts.termination_impact_id,
        contracts.account_id,
        contracts.account_owner_id,
        contracts.msa_unique_key,
        contracts.msa_contract_id,
        contracts.shield_msa_contract_id,
        contracts.msa_document_id,
        contracts.case_type_id,
        contracts.document_type_id,
        contracts.worker_name_birthdate_id,

        -- Contract Core Info
        -- This group collects info mainly from the source contract table and for mainly fields that are common to all contract types.
        -- These fields are related to the contract itself
        contracts.contract_type,
        contracts.contract_type_group,
        contracts.contract_type_main,
        contracts.status,
        contracts.is_currently_draft,
        contracts.is_abandoned_contract,
        contracts.people_list_status,
        contracts.last_status_updated_at,
        contracts.is_active_now, -- this includes internal eors as well
        contracts.admin_dash_link,
        contracts.name,
        contracts.job_title_name,
        contracts.seniority_name,
        contracts.seniority_level,
        contracts.business_unit,
        contracts.primary_product_code,
        contracts.contract_state,
        contracts.contract_country,
        contracts.employment_country,
        contracts.client_legal_entity_country,
        contracts.contract_owning_legal_entity_country,
        contracts.employment_state_final,
        contracts.timezone,
        contracts.who_reports,
        contracts.note,
        contracts.description,
        contracts.pdf,
        contracts.current_tags,
        contracts.hiring_objective,
        contracts.hiring_objective_details,
        contracts.i9_sections_1_status,
        contracts.i9_sections_2_status,
        contracts.national_register_number,
        contracts.was_in_mass_upload,
        contracts.has_required_docs,
        contracts.is_latest_contract_for_worker,
        contracts.is_usp_embedded_contract,
        contracts.contract_fields_skip_reasons,
        contracts.is_contract_created_via_api,
        contracts.is_created_through_contract_transition_flow,
        contracts.is_contract_created_via_deel_talent,
        contracts.is_likely_fake_contract,
        contracts.is_deel_internal_worker,
        contracts.rank_of_contract,

        -- Contract Main Milestones
        -- This group is for main milestone points of a contract within its whole lifecycle.
        contracts.created_at,
        contracts.created_date_category,
        contracts.first_sign,
        contracts.time_to_countersign,
        contracts.activated_at,
        contracts.deactivated_at,
        contracts.start_date,
        contracts.effective_date,
        contracts.days_to_effective_bucket,
        contracts.days_to_effective,
        contracts.expected_end_date,
        contracts.actual_end_date,
        contracts.end_date,
        contracts.invitation_date,
        contracts.sign_up_date,
        contracts.additional_docs_submitted_date,
        contracts.compliance_docs_submitted_date,
        contracts.bank_details_completed_date,
        contracts.updated_at,

        -- Contract IC specific info
        -- Fields related to the contract itself and specific to IC contracts
        contracts.ic_is_main_income,
        contracts.ic_special_clause,
        contracts.ic_attachment,
        contracts.ic_withholding_tax_percentage,
        contracts.ic_is_w9_tax_form_required,
        contracts.ic_has_w9_tax_form_uploaded,
        contracts.ic_has_misclassification_signal,
        contracts.ic_latest_misclassification_signal_created_at,
        contracts.ic_is_paid_outside_of_deel,
        contracts.is_abandoned_ic_contract,
        contracts.is_contract_payable_current_month,
        contracts.ic_is_multirate_active,
        contracts.ic_is_used_in_line_item_approval_framework,
        contracts.shield_has_early_termination_mta,
        contracts.shield_sow_client_signed_at,

        -- Contract EOR specific info
        -- Fields related to the contract itself and specific to EOR contracts
        contracts.eor_employee_contract_admin_dash_link,
        contracts.eor_country_specific_check_items_done,
        contracts.eor_signature_on_sow,
        --ec.employment_type,
        -- contracts.eor_has_work_visa,
        contracts.eor_start_date_buffer,
        contracts.eor_probation_period,
        contracts.time_to_countersign_eor_ea,
        contracts.eor_signed_sow_at,
        contracts.eor_signed_ea_at,
        contracts.eor_expected_pay_date,
        contracts.eor_employee_additional_information_reviewed_at,

        -- Contract Addons/Features
        -- Fields related addons or features that are in contract level and can be added to contract.
        contracts.is_shielded,
        contracts.ic_is_premium_active,
        contracts.has_background_check,
        contracts.has_benefits,
        contracts.has_mobility_management_fee_subscription,
        contracts.has_nda_active,
        contracts.has_dpa_active,
        contracts.has_hofy_active,
        contracts.has_provided_equipment_active,
        contracts.has_travel_insurance_active,
        contracts.has_coworking_accesses_active,
        contracts.ic_has_health_insurance,

        -- Employment Terms
        -- Fields related to compensation data of the contract.
        contracts.compensation_currency,
        contracts.compensation_scale,
        contracts.compensation_rate,
        contracts.compensation_rate_usd,
        contracts.annualized_compensation_estimated,
        contracts.annualized_compensation_estimated_usd,
        contracts.annualized_earnings,
        contracts.annualized_earnings_usd,
        contracts.is_hourly_compensation,
        contracts.compensation_effective_date,
        contracts.job_title,
        contracts.job_title_clean_grouped as job_title_group,
        contracts.job_title_clean,
        contracts.seniority_level_clean,

        -- Payments and Invoices
        -- Fields for payments and invoices that the contract have.
        contracts.payment_cycle_scale,
        contracts.payment_cycle_status,
        contracts.paid_work_last_complete_month_amount_usd,
        contracts.has_pending_ws,
        contracts.has_work_submitted_payg,
        contracts.new_or_renewal_payment,
        contracts.first_payment_at,
        contracts.last_payment_at,
        contracts.next_payment_due_at,
        contracts.latest_hourly_report_type,
        contracts.latest_hourly_report_status,
        contracts.latest_hourly_report_reported_at,
        contracts.is_salary_insight_match,
        contracts.confidence,

        -- Worker Fields
        -- Fields related to the information about the worker profile of the contract.
        contracts.worker_profile_type,
        contracts.worker_name,
        contracts.worker_first_name,
        contracts.worker_middle_name,
        contracts.worker_last_name,
        contracts.worker_email,
        contracts.worker_country,
        contracts.worker_country_full_name,
        contracts.worker_country_common_name,
        contracts.worker_country_deel_region,
        contracts.worker_country_sub_region,
        contracts.worker_country_official_name,
        contracts.worker_citizen_country,
        contracts.worker_residential_country,
        contracts.worker_tax_residence_country,
        contracts.worker_legal_company_name,
        contracts.worker_company_country,
        contracts.worker_domain,
        contracts.worker_job_title,
        contracts.worker_kyc,
        contracts.is_working_remotely,
        contracts.is_worker_invited,
        contracts.invited_worker_email,
        contracts.worker_signature,
        contracts.worker_signed_at,
        contracts.worker_created_at,
        contracts.worker_email_onboarded_at,
        contracts.worker_last_login_at,

        -- Client fields
        -- Fields related to the information about the client profile of the contract.
        contracts.client_profile_type,
        contracts.client_name,
        contracts.client_email,
        contracts.client_country,
        contracts.client_country_full_name,
        contracts.client_deel_region,
        contracts.client_sub_region,
        contracts.client_legal_company_name,
        contracts.client_company_country,
        contracts.client_domain,
        contracts.client_job_title,
        contracts.client_kyc,
        contracts.client_signature,
        contracts.eor_signature_on_ea,
        contracts.client_signed_at,
        contracts.ic_client_invited_at,
        contracts.invited_client_email,
        contracts.client_created_at,
        contracts.client_email_onboarded_at,
        contracts.client_last_login_at,

        -- Organizations
        -- Fields related to the organization that the contract is arranged with.
        contracts.company_name,
        contracts.legal_company_name_clean,
        contracts.company_size_segment,
        contracts.company_segment,
        contracts.industry,
        contracts.organization_country_code,
        contracts.org_country_full_name,
        contracts.org_country_common_name,
        contracts.org_country_official_name,
        contracts.org_country_deel_region,
        contracts.org_country_sub_region,
        contracts.has_paygroup_tag,
        contracts.org_first_payment_date,
        contracts.deel_hr_access_status_changed_at,
        contracts.time_from_client_entity_to_contract_creation_days,

        -- Salesforce Fields
        -- Fields that are coming from salesforce and related to the contract.
        contracts.account_name,
        contracts.account_csm_segment,
        contracts.cs_customer_tier,
        contracts.account_owner_name,
        contracts.is_account_owner_active,
        contracts.account_owner_products,
        contracts.account_owner_manager_id,
        contracts.account_owner_manager_name,
        contracts.csm_name,
        contracts.csm_email,
        contracts.csm_manager_name,
        contracts.csm_manager_email,
        contracts.csm_senior_manager_name,
        contracts.csm_senior_manager_email,
        contracts.csm_segment,
        contracts.csm_title,
        contracts.csm_sub_department,
        contracts.csm_region,

        -- Terminations
        -- Fields related to the termination flow of the contract.
        -- Termination flow is initiated when there is going to be a termination. This are not set from the beginning of contract creation flow.
        contracts.termination_reason,
        contracts.termination_impact,
        contracts.termination_type,
        contracts.termination_description,
        contracts.hris_termination_status,
        contracts.termination_notice_days_group,
        contracts.termination_notice_days,
        contracts.has_termination_details,
        contracts.is_termination_addressable,
        contracts.is_termination_executed,
        contracts.was_terminated_before_activation,
        contracts.termination_end_date,
        contracts.termination_desired_end_date,
        contracts.termination_created_at,
        contracts.termination_updated_at,
        contracts.is_terminated_via_ui_worker_termination_flow,
        contracts.ic_termination_initiated_by_side,
        contracts.ic_termination_letter_created_at,
        contracts.ic_termination_letter_signed_at,
        contracts.ic_termination_letter_client_signed_at,
        contracts.ic_termination_letter_worker_signed_at,
        contracts.hris_termination_last_date_of_work,
        contracts.hris_termination_client_confirmed_at,

        -- MSA Data
        -- Fields related to msa agreement of the contract.
        -- shield_msa for shielded ic, gp_client_agreement for gp, eor_msa for eor and peo_csa for peo contracts.
        contracts.msa_type,
        contracts.msa_admin_dash_link,
        contracts.msa_effective_date,
        contracts.msa_deel_signed_at,
        contracts.msa_client_signed_at,
        contracts.msa_created_at,
        contracts.msa_updated_at,

        -- CDD Screenings
        -- Fields that are related to the cdd screening of the contract
        contracts.cdd1_status,
        contracts.cdd1_screening_number_per_organization,
        contracts.cdd1_date_of_screening,
        contracts.cdd1_created_at,
        contracts.cdd1_updated_at,
        contracts.cdd2_status,
        contracts.cdd2_created_at,
        contracts.cdd2_updated_at,

        -- Visa Data
        -- Fields that explain the migration status of the worker
        contracts.has_work_visa,
        contracts.is_visa_sponsored_by_deel,

        -- Contract Revenue
        -- Fields for revenue gerneated by the contract
        contracts.unique_months_generating_revenue,
        contracts.avg_monthly_revenue,
        contracts.avg_monthly_saas_revenue_last_6_months,
        contracts.eor_has_mobility_management_fee_revenue,
        contracts.has_immigration_revenue,
        contracts.total_revenue,
        contracts.first_revenue_date,

        -- Contract Movements
        -- These fields are only filled if there is a following contract started after the original
        -- contract for the same hris_profile_id
        contracts.contract_id_next,
        contracts.contract_type_group_next,
        contracts.contract_type_main_next,
        contracts.days_to_reactivate,
        contracts.reactivation_is_within_abs90_days,
        contracts.is_activated_before_reactivation,
        contracts.deactivated_at_next,
        contracts.activated_at_next,

        -- Equity
        contracts.count_equity_tax_events_by_client,
        contracts.count_equity_tax_events_by_deel_admin,

        -- Benefits offer and enrollment fields ONLY GP & EOR on 8 JULY 2025
        contracts.is_healthcare_benefit_offered,
        contracts.is_life_benefit_offered,
        contracts.is_pension_benefit_offered,
        contracts.is_meal_voucher_offered,
        contracts.is_fertility_benefit_offered,
        contracts.is_mental_health_benefit_offered,
        contracts.is_enrolled_to_healthcare_benefit,
        contracts.is_enrolled_to_life_benefit,
        contracts.is_enrolled_to_pension_benefit,
        contracts.is_enrolled_to_meal_voucher_benefit,
        contracts.is_enrolled_to_fertility_benefit,
        contracts.is_enrolled_to_mental_health_benefit,
        contracts.is_healthcare_benefit_mandatory,
        contracts.is_life_benefit_mandatory,
        contracts.is_pension_benefit_mandatory,
        contracts.is_meal_voucher_benefit_mandatory,
        contracts.is_fertility_benefit_mandatory,
        contracts.is_mental_health_benefit_mandatory,
        contracts.is_ben_admin,

        -- DFS Contract Flag
        contracts.is_dfs_contract

    from
        {{ ref('int_contracts') }} as contracts
)

select *
from final
