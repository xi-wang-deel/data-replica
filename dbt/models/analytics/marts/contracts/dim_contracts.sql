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
        contract_id,
        contract_oid,
        creator_profile_id,
        hris_profile_id,
        job_title_id,
        seniority_id,
        template_id,
        custom_template_id,
        shield_msa_contract_id,
        national_register_number,
        admin_dash_link,
        name,
        job_title_name,
        contract_type_main,
        contract_type_group,
        contract_type,
        status,
        people_list_status,
        currency,
        state,
        country,
        timezone,
        who_reports,
        note,
        description,
        special_clause,
        pdf,
        attachment,
        current_tags,
        days_to_start_bucket,
        termination_notice_days_group,
        time_to_countersign,
        days_to_start,
        termination_notice_days,
        withholding_tax_percentage,
        approves,
        is_main_income,
        is_contractor_invited,
        may_have_equity,
        signed_completion_date,
        initial_effective_date,
        effective_date,
        first_sign,
        additional_information_reviewed_at,
        completion_date,
        completed_at,
        created_at,
        updated_at,

        -- Derived Contract fields
        team_id,
        employee_or_contractor_name, -- For EOR type take this info from employee contract
        invited_employee_or_contractor_email,
        i9_sections_1_status,
        i9_sections_2_status,
        seniority_name,
        seniority_level,
        contract_po_number,
        created_date_category,
        is_active_now, -- this includes internal eors as well
        is_shielded,
        is_premium,
        has_mobility_management_fee_subscription,
        has_benefits,
        was_in_mass_upload,
        has_background_check,
        has_pending_ws,
        is_eligible_for_advance,
        has_work_submitted_payg,
        is_w9_tax_form_required,
        has_w9_tax_form_uploaded,
        has_start_date_on_creation,
        has_end_date_on_creation,
        is_only_missing_country,
        is_only_missing_seniority,
        is_only_missing_jobtitle,
        country_specific_check_items_done,
        ic_paid_work_last_complete_month,
        has_misclassification_signal,
        latest_misclassification_signal_created_at,
        last_status_updated_at,
        activated_at,
        deactivated_at,

        -- EOR fields
        eor_team_id,
        employee_profile_id,
        has_work_visa,
        eor_start_date_buffer,
        eor_expected_pay_date,

        -- GP fields
        gp_start_date,
        rate,

        -- Contractor fields
        contractor_profile_id,
        contractor_user_id,
        invited_contractor_email,
        contractor_profile_type,
        contractor_name,
        contractor_signature,
        contractor_job_title,
        contractor_email,
        contractor_country,
        contractor_legal_company_name,
        contractor_company_country,
        contractor_domain,
        contractor_kyc,
        is_latest_contract_for_contractor,
        contractor_signed_at,
        contractor_signed_at_updated_date,
        contractor_edd1_approval_date,
        contractor_invited_at,
        contractor_email_onboarded_at,
        contractor_first_client_invoice_at,
        contractor_last_login_at,
        contractor_last_paid_invoice_at,
        contractor_profile_blocked_at,
        contractor_created_at,

        -- Client fields
        client_profile_id,
        client_legal_entity_id,
        client_user_id,
        invited_client_email,
        client_profile_type,
        client_name,
        client_signature,
        client_job_title,
        client_email,
        client_country,
        client_legal_company_name,
        client_company_country,
        client_domain,
        client_kyc,
        client_signed_at,
        client_edd1_approval_date,
        client_invited_at,
        client_created_at,
        client_email_onboarded_at,
        client_first_client_invoice_at,
        client_last_login_at,
        client_last_paid_invoice_at,
        client_profile_blocked_at,

        -- Organization info
        organization_id,
        company_name,
        legal_company_name_clean,
        company_size_segment,
        company_segment,
        industry,
        legal_entity_country_code,
        first_payment_date,
        deel_hr_access_status_changed_at,

        -- Salary and payment insights
        confidence,
        payment_cycle_scale,
        payment_cycle_status,
        month_scaling,
        salary_histogram_bucket,
        is_salary_insight_match,
        first_payment_at,
        last_payment_at,
        next_payment_due_at,

        -- Salesforce fields
        owner_id,
        account_id,
        account_name,
        account_owner,
        account_csm_segment,
        csm,
        csm_email,
        cs_customer_tier,
        account_owner_user_name,
        account_owner_manager_name,

        -- Terminations
        is_contract_terminated,
        termination_desciption,
        termination_reason,
        termination_created_at,
        termination_updated_at,

        -- Hourly report
        latest_hourly_report_type,
        latest_hourly_report_status,
        latest_hourly_report_reported_at,

        -- Edd screenings
        latest_edd1_status,
        latest_edd1_created_at,
        latest_edd1_updated_at,
        latest_edd2_status,
        latest_edd2_created_at,
        latest_edd2_updated_at

    from
        {{ ref('int_contracts') }}

)

select *
from final
