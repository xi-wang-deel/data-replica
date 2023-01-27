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
    has_more_than_one_employee_agreement_sent,
    work_eligibility_put_onhold_timestamp,
    ea_signing_paused_timestamp,
    ex_rejected_additonal_info_timestamp,
    ex_rejected_payroll_compliance_details_timestamp,
    ex_rejected_compliance_docs_timestamp,
    ex_rejected_work_eligibility_details_timestamp,
    onboarding_checklist_items_done,
    invited_employee_email,
    is_ea_signed_by_employee,
    last_actioner_email

from {{ ref('base_eor_employee_onboarding_flows') }}
