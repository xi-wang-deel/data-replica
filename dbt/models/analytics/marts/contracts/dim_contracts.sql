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

        -- Core Contract fields
        contracts.contract_id,
        contracts.contract_oid,
        contracts.creator_profile_id,
        contracts.hris_profile_id,
        contracts.job_title_id,
        contracts.seniority_id,
        contracts.template_id,
        contracts.custom_template_id,
        contracts.shield_msa_contract_id,
        contracts.national_register_number,
        contracts.admin_dash_link,
        contracts.name,
        contracts.job_title_name,
        contracts.contract_type_main,
        contracts.contract_type_group,
        contracts.contract_type,
        contracts.status,
        contracts.people_list_status,
        contracts.currency,
        contracts.state,
        contracts.country,
        contracts.timezone,
        contracts.who_reports,
        contracts.note,
        contracts.description,
        contracts.special_clause,
        contracts.pdf,
        contracts.attachment,
        contracts.current_tags,
        contracts.days_to_start_bucket,
        contracts.termination_notice_days_group,
        contracts.time_to_countersign,
        contracts.days_to_start,
        contracts.termination_notice_days,
        contracts.withholding_tax_percentage,
        contracts.approves,
        contracts.is_main_income,
        contracts.is_contractor_invited,
        contracts.may_have_equity,
        contracts.signed_completion_date,
        contracts.initial_effective_date,
        contracts.effective_date,
        contracts.first_sign,
        contracts.additional_information_reviewed_at,
        contracts.completion_date,
        contracts.completed_at,
        contracts.created_at,
        contracts.updated_at,

        -- Derived Contract fields
        contracts.team_id,
        contracts.employee_or_contractor_name, -- For EOR type take this info from employee contract
        contracts.invited_employee_or_contractor_email,
        contracts.i9_sections_1_status,
        contracts.i9_sections_2_status,
        contracts.seniority_name,
        contracts.seniority_level,
        contracts.contract_po_number,
        contracts.created_date_category,
        contracts.is_active_now, -- this includes internal eors as well
        contracts.is_shielded,
        contracts.is_premium,
        contracts.has_mobility_management_fee_subscription,
        contracts.has_benefits,
        contracts.was_in_mass_upload,
        contracts.has_background_check,
        contracts.has_pending_ws,
        contracts.is_eligible_for_advance,
        contracts.has_work_submitted_payg,
        contracts.is_w9_tax_form_required,
        contracts.has_w9_tax_form_uploaded,
        contracts.has_start_date_on_creation,
        contracts.has_end_date_on_creation,
        contracts.is_only_missing_country,
        contracts.is_only_missing_seniority,
        contracts.is_only_missing_jobtitle,
        contracts.country_specific_check_items_done,
        contracts.ic_paid_work_last_complete_month,
        contracts.has_misclassification_signal,
        contracts.has_nda_active,
        contracts.has_dpa_active,
        contracts.has_hofy_active,
        contracts.has_travel_insurance_active,
        contracts.has_wework_active,
        contracts.latest_misclassification_signal_created_at,
        contracts.last_status_updated_at,
        contracts.activated_at,
        contracts.deactivated_at,

        -- EOR fields
        contracts.eor_team_id,
        contracts.employee_profile_id,
        contracts.has_work_visa,
        contracts.eor_start_date_buffer,
        contracts.eor_expected_pay_date,

        -- GP fields
        contracts.gp_start_date,
        contracts.rate,

        -- Contractor fields
        contracts.contractor_profile_id,
        contracts.contractor_user_id,
        contracts.invited_contractor_email,
        contracts.contractor_profile_type,
        contracts.contractor_name,
        contracts.contractor_signature,
        contracts.contractor_job_title,
        contracts.contractor_email,
        contracts.contractor_country,
        contracts.contractor_legal_company_name,
        contracts.contractor_company_country,
        contracts.contractor_domain,
        contracts.contractor_kyc,
        contracts.is_latest_contract_for_contractor,
        contracts.contractor_signed_at,
        contracts.contractor_signed_at_updated_date,
        contracts.contractor_edd1_approval_date,
        contracts.contractor_invited_at,
        contracts.contractor_email_onboarded_at,
        contracts.contractor_first_client_invoice_at,
        contracts.contractor_last_login_at,
        contracts.contractor_last_paid_invoice_at,
        contracts.contractor_profile_blocked_at,
        contracts.contractor_created_at,

        -- Client fields
        contracts.client_profile_id,
        contracts.client_legal_entity_id,
        contracts.client_user_id,
        contracts.invited_client_email,
        contracts.client_profile_type,
        contracts.client_name,
        contracts.client_signature,
        contracts.client_job_title,
        contracts.client_email,
        contracts.client_country,
        contracts.client_legal_company_name,
        contracts.client_company_country,
        contracts.client_domain,
        contracts.client_kyc,
        contracts.client_signed_at,
        contracts.client_edd1_approval_date,
        contracts.client_invited_at,
        contracts.client_created_at,
        contracts.client_email_onboarded_at,
        contracts.client_first_client_invoice_at,
        contracts.client_last_login_at,
        contracts.client_last_paid_invoice_at,
        contracts.client_profile_blocked_at,

        -- Organization info
        contracts.organization_id,
        contracts.company_name,
        contracts.legal_company_name_clean,
        contracts.company_size_segment,
        contracts.company_segment,
        contracts.industry,
        contracts.legal_entity_country_code,
        contracts.first_payment_date,
        contracts.deel_hr_access_status_changed_at,

        -- Salary and payment insights
        contracts.confidence,
        contracts.payment_cycle_scale,
        contracts.payment_cycle_status,
        contracts.month_scaling,
        contracts.salary_histogram_bucket,
        contracts.is_salary_insight_match,
        iff(cpm.contract_id is not null, true, false) as is_contract_payable_current_month,
        contracts.new_or_renewal_payment,
        contracts.first_payment_at,
        contracts.last_payment_at,
        contracts.next_payment_due_at,

        -- Salesforce fields
        contracts.owner_id,
        contracts.account_id,
        contracts.account_name,
        contracts.account_owner,
        contracts.account_csm_segment,
        contracts.csm,
        contracts.csm_email,
        contracts.cs_customer_tier,
        contracts.account_owner_user_name,
        contracts.account_owner_manager_name,

        -- Terminations
        contracts.is_contract_terminated,
        contracts.termination_desciption,
        contracts.termination_reason,
        contracts.termination_created_at,
        contracts.termination_updated_at,

        -- Hourly report
        contracts.latest_hourly_report_type,
        contracts.latest_hourly_report_status,
        contracts.latest_hourly_report_reported_at,

        -- Edd screenings
        contracts.latest_edd1_status,
        contracts.latest_edd1_created_at,
        contracts.latest_edd1_updated_at,
        contracts.latest_edd2_status,
        contracts.latest_edd2_created_at,
        contracts.latest_edd2_updated_at,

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
)

select *
from final
