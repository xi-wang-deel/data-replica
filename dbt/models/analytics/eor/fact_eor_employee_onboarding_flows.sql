{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    onboarding_id,
    eor_contract_id,
    current_step,
    employee_manager_link,

--Onboarding step
    is_completed,
    onboarding_compliance_docs_status,
    onboarding_payroll_and_compliance_details_status,
    onboarding_work_eligibility_status,
    onboarding_ea_general_status,
    onboarding_ea_additional_details_status,
    onboarding_ea_signing_status,

--Awaiting Countersign step
    awaiting_countersign_affiliate_status,
    awaiting_countersign_bank_details_status,
    awaiting_countersign_deposit_status,
    created_at,
    updated_at,

-- Work Eligibility data
    work_eligibility_data_issue_url,
    work_eligibility_data_issue_key,
    work_eligibility_data_onhold_description,
    work_eligibility_data_onhold_eta_resume_date,
    work_eligibility_data_onhold_reason,

-- EA signing paused
    ea_signing_paused_reason,
    ea_signing_paused_estimated_resume_date,

-- Post - active
    active_compliance_docs_status,
    active_employment_info_update_status,
    active_payroll_info_update_status,
    active_missing_onboarding_data_status,

-- Onboarding logs - timestamps (most recent per event)

    employee_clicked_activation_link_timestamp,
    employee_provided_additional_info_timestamp_first_attempt,
    employee_provided_additional_info_timestamp_last_attempt,
    employee_provided_payroll_compliance_details_timestamp_first_attempt,
    employee_provided_payroll_compliance_details_timestamp_last_attempt,
    employee_provided_work_eligibility_details_timestamp_first_attempt,
    employee_provided_work_eligibility_details_timestamp_last_attempt,
    employee_provided_compliance_docs_timestamp_first_attempt,
    employee_provided_compliance_docs_timestamp_last_attempt,
    employee_provided_bank_details_timestamp_first_attempt,
    employee_provided_bank_details_timestamp_last_attempt,
    ex_approved_additonal_info_timestamp,
    ex_approved_payroll_compliance_details_timestamp,
    ex_approved_compliance_docs_timestamp,
    ex_approved_work_eligibility_details_timestamp,
    ex_sent_ea_timestamp_first_attempt,
    ex_sent_ea_timestamp_last_attempt,
    employee_signed_ea_timestamp,
    deposit_marked_as_paid_timestamp,
    all_docs_approved_waiting_for_ea_countersign_timestamp,
    employee_onboarded_timestamp,
    deel_countersigned_ea_timestamp,
    number_of_employee_agreements_sent,
    number_of_total_rejections,
    number_of_additional_details_rejections,
    number_of_compliance_docs_rejections,
    number_of_work_eligibility_rejections,
    number_of_payroll_details_rejections,
    cancellation_actioner_email,
    cancellation_actioner_type,
    has_more_than_one_employee_agreement_sent,
    work_eligibility_put_onhold_timestamp,
    ea_signing_paused_timestamp,
    cancelled_timestamp,
    ex_rejected_additonal_info_timestamp,
    ex_rejected_payroll_compliance_details_timestamp,
    ex_rejected_compliance_docs_timestamp,
    ex_rejected_work_eligibility_details_timestamp,
    active_employee_provided_compliance_docs_timestamp_last_attempt,
    active_employee_updated_employment_info_timestamp_last_attempt,
    active_employee_updated_payroll_info_timestamp_last_attempt,
    active_employee_provided_mising_data_timestamp_last_attempt,
    active_ex_approved_compliance_docs_timestamp_last_attempt,
    active_ex_approved_employment_info_timestamp_last_attempt,
    active_ex_approved_payroll_info_timestamp_last_attempt,
    active_ex_approved_mising_data_timestamp_last_attempt,
    onboarding_checklist_items_done,
    invited_employee_email,
    is_ea_signed_by_employee,
    last_actioner_email,
    -- Flags
    has_additional_info_provided,
    has_compliance_docs_provided,
    has_payroll_and_compliance_details_provided,
    has_work_eligibility_provided,
    is_ea_countersigned,
    -- General onboarding duration
    onboarding_duration_days,
    onboarding_duration_business_days,


  -- How much time onboarding tasks wait on current status?

    -- Actionable by Deel
        -- ONBOARDING TASKS
        -- HRX to review additional info
        duration_hours_since_employee_provided_additional_info_last_attempt,
        duration_business_hours_since_employee_provided_additional_info_last_attempt,
        -- HRX to review work eligibility

        duration_hours_since_employee_provided_compliance_docs_last_attempt,
        duration_business_hours_since_employee_provided_compliance_docs_last_attempt,
        -- HRX to review compliance documents

        duration_hours_since_employee_provided_payroll_compliance_details_last_attempt,
        duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt,
        -- HRX to review payroll & compliance details

        duration_hours_since_employee_provided_work_eligibility_details_last_attempt,
        duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt,
        -- HRX to send employee agreement

        duration_hours_since_awaiting_to_send_employee_agreement_last_attempt,
        duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt,

        -- Oldest task actionable by HRX
        duration_business_hours_since_oldest_event_actionable_by_deel,

        -- POST-ACTIVE TASKS
        -- Active contract - HRX to review compliance_docs
        active_duration_hours_since_employee_provided_compliance_docs_last_attempt,
        active_duration_business_hours_since_employee_provided_compliance_docs_last_attempt,

        -- Active contract - HRX to review compliance_docs
        active_duration_hours_since_employee_updated_employment_info_last_attempt,
        active_duration_business_hours_since_employee_updated_employment_info_last_attempt,

        -- Active contract - HRX to review compliance_docs
        active_duration_hours_since_employee_updated_payroll_info_last_attempt,
        active_duration_business_hours_since_employee_updated_payroll_info_last_attempt,

        -- Active contract - HRX to review compliance_docs
        active_duration_hours_since_employee_provided_mising_data_last_attempt,
        active_duration_business_hours_since_employee_provided_mising_data_last_attempt,

        -- Oldest active task actionable by HRX
        active_duration_hours_since_oldest_event_actionable_by_deel,
        active_duration_business_hours_since_oldest_event_actionable_by_deel,

    --Actionable by employee
        duration_hours_since_welcome_email_sent,
        duration_hours_since_ex_sent_ea_last_attempt,
        duration_hours_since_awaiting_additional_info_submit,
        duration_hours_since_awaiting_compliance_docs_submit,
        duration_hours_since_awaiting_payroll_and_compliance_details_submit,
        duration_hours_since_awaiting_work_eligibility_submit,
        duration_hours_since_additional_info_rejected,
        duration_hours_since_compliance_docs_rejected,
        duration_hours_since_payroll_and_compliance_details_rejected,
        duration_hours_since_work_eligibility_rejected,

    --Onhold or paused
        duration_hours_since_work_eligibility_put_onhold,
        duration_hours_since_ea_signing_paused,

    -- Dimensions for HRX Daily Tasks dashboard
        duration_hours_since_last_onboarding_update,
        duration_business_hours_since_last_onboarding_update,
        is_aged_or_expired,
        aged_or_expired_category,
        is_actionable_by_deel,
        is_active_actionable_by_deel

from {{ ref('base_eor_employee_onboarding_flows') }}
