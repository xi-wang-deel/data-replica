-- dim_contracts.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with final as (
    select

        -- Contract Core info
        -- IDs
        contracts.contract_id,
        contracts.contract_oid,
        contracts.eor_contract_id,
        contracts.eor_employee_contract_id,
        contracts.eor_employee_contract_oid,
        contracts.creator_profile_id,
        contracts.hris_profile_id,
        contracts.template_id,
        contracts.custom_template_id,
        contracts.team_id, -- For EOR type take this info from employee contract
        contracts.job_title_id,
        contracts.seniority_id,
        contracts.msa_unique_key,
        contracts.msa_contract_id,
        contracts.shield_msa_contract_id,
        contracts.msa_document_id,

        -- Strings
        contracts.admin_dash_link,
        contracts.eor_employee_contract_admin_dash_link,
        contracts.name,
        contracts.contract_type_main,
        contracts.contract_type_group,
        contracts.contract_type,
        contracts.status,
        contracts.people_list_status,
        contracts.state,
        contracts.country,
        contracts.timezone,
        contracts.who_reports,
        contracts.note,
        contracts.description,
        contracts.ic_special_clause,
        contracts.pdf,
        contracts.ic_attachment,
        contracts.current_tags,
        contracts.i9_sections_1_status,
        contracts.i9_sections_2_status,
        contracts.hiring_objective,
        contracts.hiring_objective_details,
        contracts.invited_worker_email,
        contracts.job_title_name,
        {{ generate_job_title_group('contracts.job_title_name', 'ec.job_title') }} as job_title_group,
        contracts.seniority_name,
        contracts.seniority_level,
        contracts.worker_signature,
        contracts.eor_signature_on_sow,
        -- Numbers
        contracts.national_register_number,
        contracts.created_date_category,
        contracts.days_to_effective_bucket,
        contracts.termination_notice_days_group,
        contracts.time_to_countersign,
        contracts.time_to_countersign_eor_ea,
        contracts.days_to_effective,
        contracts.termination_notice_days,
        contracts.ic_withholding_tax_percentage,
        -- Booleans
        contracts.is_active_now, -- this includes internal eors as well
        contracts.ic_is_main_income,
        contracts.is_worker_invited,
        contracts.was_in_mass_upload,
        contracts.has_background_check,
        contracts.ic_is_w9_tax_form_required,
        contracts.ic_has_w9_tax_form_uploaded,
        contracts.eor_country_specific_check_items_done,
        contracts.ic_has_misclassification_signal,
        iff(cpm.contract_id is not null, true, false) as is_contract_payable_current_month,
        contracts.ic_is_paid_outside_of_deel,
        contracts.is_latest_contract_for_worker,
        contracts.is_abandoned_ic_contract,
        contracts.is_usp_embedded_contract,
        -- Dates
        contracts.effective_date,
        contracts.first_sign,
        -- Timestamps
        contracts.worker_signed_at,
        contracts.eor_signed_sow_at,
        contracts.eor_signed_ea_at,
        contracts.ic_contractor_invited_at,
        contracts.eor_employee_additional_information_reviewed_at,
        contracts.ic_latest_misclassification_signal_created_at,
        contracts.last_status_updated_at,
        contracts.start_date,
        contracts.expected_end_date,
        contracts.actual_end_date,
        contracts.end_date,
        contracts.created_at,
        contracts.updated_at,
        contracts.activated_at,
        contracts.deactivated_at,
        contracts.employment_term_effective_date,
        contracts.employment_country,
        contracts.has_benefits,

        -- Addon/Feature
        contracts.is_shielded,
        contracts.is_premium,
        contracts.has_mobility_management_fee_subscription,
        contracts.has_nda_active,
        contracts.has_dpa_active,
        contracts.has_hofy_active,
        contracts.has_provided_equipment_active,
        contracts.has_travel_insurance_active,
        contracts.has_wework_active,

        -- Revenue
        contracts.unique_months_generating_revenue,
        contracts.avg_monthly_revenue,
        contracts.total_revenue,
        contracts.first_revenue_date,

        -- EOR specific fields
        contracts.eor_team_id,
        --ec.employment_type,
        contracts.eor_start_date_buffer,
        ec.probation_period as eor_probation_period,
        contracts.eor_has_work_visa,
        contracts.eor_expected_pay_date,

        -- Worker (Workers of all contract types)
        -- IDs
        contracts.worker_profile_id,
        contracts.worker_user_id,
        contracts.worker_country_id,
        -- Strings
        contracts.worker_profile_type,
        contracts.worker_name,
        contracts.worker_first_name,
        contracts.worker_last_name,
        contracts.worker_job_title,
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
        contracts.worker_kyc,
        -- Timestamps
        contracts.worker_email_onboarded_at,
        contracts.worker_last_login_at,
        contracts.worker_created_at,

        -- Client fields
        -- IDs
        contracts.client_profile_id,
        contracts.legal_client_profile_id,
        contracts.client_legal_entity_id,
        contracts.client_user_id,
        contracts.client_country_id,
        -- Strings
        contracts.client_profile_type,
        contracts.client_name,
        contracts.client_signature,
        contracts.eor_signature_on_ea,
        contracts.client_job_title,
        contracts.client_email,
        contracts.invited_client_email,
        contracts.client_country,
        contracts.client_country_full_name,
        contracts.client_deel_region,
        contracts.client_sub_region,
        contracts.client_legal_company_name,
        contracts.client_company_country,
        contracts.client_domain,
        contracts.client_kyc,

        -- Strings
        contracts.client_signed_at,
        contracts.ic_client_invited_at,
        contracts.client_created_at,
        contracts.client_email_onboarded_at,
        contracts.client_last_login_at,

        -- Payments / Salary
        -- Strings
        contracts.confidence,
        contracts.compensation_currency,
        contracts.compensation_scale,
        contracts.payment_cycle_scale,
        contracts.payment_cycle_status,
        -- Numbers
        contracts.compensation_rate,
        contracts.compensation_rate_usd,
        contracts.annualized_compensation_estimated,
        contracts.annualized_compensation_estimated_usd,
        contracts.latest_hourly_report_type,
        contracts.latest_hourly_report_status,
        -- Booleans
        contracts.is_hourly_compensation,
        contracts.paid_work_last_complete_month_amount_usd,
        contracts.has_pending_ws,
        contracts.has_work_submitted_payg,
        contracts.is_salary_insight_match,
        contracts.new_or_renewal_payment,
        -- Timestamps
        contracts.latest_hourly_report_reported_at,
        contracts.first_payment_at,
        contracts.last_payment_at,
        contracts.next_payment_due_at,

        -- MSA Data
        contracts.msa_type,
        contracts.msa_admin_dash_link,
        contracts.msa_effective_date,
        contracts.msa_deel_signed_at,
        contracts.msa_client_signed_at,
        contracts.msa_created_at,
        contracts.msa_updated_at,

        -- Organization info
        contracts.organization_id,
        contracts.org_country_id,
        contracts.company_name,
        contracts.legal_company_name_clean,
        contracts.company_size_segment,
        contracts.company_segment,
        contracts.industry,
        contracts.legal_entity_country_code,
        contracts.organization_country,
        contracts.org_country_full_name,
        contracts.org_country_common_name,
        contracts.org_country_official_name,
        contracts.org_country_deel_region,
        contracts.org_country_sub_region,
        contracts.org_first_payment_date,
        contracts.deel_hr_access_status_changed_at,
        contracts.time_from_client_entity_to_contract_creation_days,

        -- Salesforce fields
        contracts.account_id,
        contracts.account_name,
        contracts.account_csm_segment,
        contracts.cs_customer_tier,
        contracts.account_owner_id,
        contracts.account_owner_name,
        contracts.is_account_owner_active,
        contracts.account_owner_products,
        contracts.account_owner_manager_id,
        contracts.account_owner_manager_name,
        contracts.csm_name,
        contracts.csm_email,
        contracts.csm_manager_name,
        contracts.csm_segment,
        contracts.csm_title,
        contracts.csm_sub_department,

        -- Terminations
        contracts.termination_id,
        contracts.termination_reason_id,
        contracts.termination_reason,
        contracts.ic_termination_initiated_by_side,
        contracts.termination_type,
        contracts.termination_description,
        contracts.hris_termination_status,
        contracts.has_termination_details,
        contracts.is_termination_addressable,
        contracts.is_termination_executed,
        contracts.termination_end_date,
        contracts.termination_desired_end_date,
        contracts.termination_created_at,
        contracts.termination_updated_at,
        contracts.ic_termination_letter_created_at,
        contracts.ic_termination_letter_signed_at,
        contracts.ic_termination_letter_client_signed_at,
        contracts.ic_termination_letter_worker_signed_at,
        contracts.hris_termination_last_date_of_work,
        contracts.hris_termination_client_confirmed_at,

        -- Cdd screenings
        contracts.cdd1_status,
        contracts.cdd2_status,
        contracts.cdd1_screening_number_per_organization,
        contracts.cdd1_date_of_screening,
        contracts.cdd1_created_at,
        contracts.cdd1_updated_at,
        contracts.cdd2_created_at,
        contracts.cdd2_updated_at,

        -- Contract movements
        movements.contract_id_next,
        movements.contract_type_group_next,
        movements.contract_type_main_next,
        movements.avg_monthly_revenue_next,
        movements.total_revenue_diff,
        movements.days_to_reactivate,
        movements.reactivation_is_within_abs90_days,
        movements.is_activated_before_reactivation,
        movements.deactivated_at_next,
        movements.activated_at_next

    from
        {{ ref('int_contracts') }} as contracts
        left join {{ ref('int_contract_payable_monthly') }} as cpm
            on
                contracts.contract_id = cpm.contract_id
                and date_trunc('month', current_date) = cpm.issued_month
        left join {{ ref('int_contract_movements') }} as movements
            on contracts.contract_id = movements.contract_id
        left join {{ ref('int_eor_contracts') }} as ec
            on contracts.contract_id = ec.contract_id
)

select *
from final
