{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"],
    enabled = False
) }}

select
    onboarding_id,
    eor_contract_id,
    current_step in ('Cancelled', 'Active', 'Onboarded', 'PostOnboarding') as is_completed,

    -- Step 0 - client signed SOW - 100%
    created_at is not null as step0_has_client_signed_sow,
    created_at as step0_client_signed_sow_timestamp,

    -- Step 1 - employee opened invitation email and clicked activation link
    iff(employee_clicked_activation_link_timestamp is not null, true, false) as step1_has_employee_clicked_activation_link,
    iff(step1_has_employee_clicked_activation_link = true, employee_clicked_activation_link_timestamp, null)
        as step1_employee_clicked_activation_link_timestamp,
    datediff(hour, step0_client_signed_sow_timestamp, step1_employee_clicked_activation_link_timestamp)
        as step1_hours_to_completed_since_onboarding_created,
    datediff(day, step0_client_signed_sow_timestamp, step1_employee_clicked_activation_link_timestamp)
        as step1_days_to_completed_since_onboarding_created,
    datediff(week, step0_client_signed_sow_timestamp, step1_employee_clicked_activation_link_timestamp)
        as step1_weeks_to_completed_since_onboarding_created,
    datediff(month, step0_client_signed_sow_timestamp, step1_employee_clicked_activation_link_timestamp)
        as step1_months_to_completed_since_onboarding_created,
    datediff(hour, step0_client_signed_sow_timestamp, step1_employee_clicked_activation_link_timestamp)
        as step1_hours_to_completed_since_previous_step,
    datediff(day, step0_client_signed_sow_timestamp, step1_employee_clicked_activation_link_timestamp) as step1_days_to_completed_since_previous_step,
    datediff(week, step0_client_signed_sow_timestamp, step1_employee_clicked_activation_link_timestamp)
        as step1_weeks_to_completed_since_previous_step,
    datediff(month, step0_client_signed_sow_timestamp, step1_employee_clicked_activation_link_timestamp)
        as step1_months_to_completed_since_previous_step,

    -- Step 2 employee provided additional details
    iff(onboarding_ea_additional_details_status in ('EAAdditionalDetailsApproved', 'EAAdditionalDetailsRejected', 'AwaitingReview'), true, false)
        as step2_has_additional_details_provided,
    iff(step2_has_additional_details_provided = true, employee_provided_additional_info_timestamp_last_attempt, null)
        as step2_additional_details_provided_timestamp,
    datediff(hour, step0_client_signed_sow_timestamp, step2_additional_details_provided_timestamp)
        as step2_hours_to_completed_since_onboarding_created,
    datediff(day, step0_client_signed_sow_timestamp, step2_additional_details_provided_timestamp) as step2_days_to_completed_since_onboarding_created,
    datediff(week, step0_client_signed_sow_timestamp, step2_additional_details_provided_timestamp)
        as step2_weeks_to_completed_since_onboarding_created,
    datediff(month, step0_client_signed_sow_timestamp, step2_additional_details_provided_timestamp)
        as step2_months_to_completed_since_onboarding_created,
    datediff(hour, step1_employee_clicked_activation_link_timestamp, step2_additional_details_provided_timestamp)
        as step2_hours_to_completed_since_previous_step,
    datediff(day, step1_employee_clicked_activation_link_timestamp, step2_additional_details_provided_timestamp)
        as step2_days_to_completed_since_previous_step,
    datediff(week, step1_employee_clicked_activation_link_timestamp, step2_additional_details_provided_timestamp)
        as step2_weeks_to_completed_since_previous_step,
    datediff(month, step1_employee_clicked_activation_link_timestamp, step2_additional_details_provided_timestamp)
        as step2_months_to_completed_since_previous_step,

    -- Step 3 employee provided additional details
    iff(onboarding_ea_additional_details_status in ('EAAdditionalDetailsApproved'), true, false) as step3_has_additional_details_approved,
    iff(step3_has_additional_details_approved = true, ex_approved_additonal_info_timestamp, null) as step3_additional_details_approved_timestamp,
    datediff(hour, step0_client_signed_sow_timestamp, step3_additional_details_approved_timestamp)
        as step3_hours_to_completed_since_onboarding_created,
    datediff(day, step0_client_signed_sow_timestamp, step3_additional_details_approved_timestamp) as step3_days_to_completed_since_onboarding_created,
    datediff(week, step0_client_signed_sow_timestamp, step3_additional_details_approved_timestamp)
        as step3_weeks_to_completed_since_onboarding_created,
    datediff(month, step0_client_signed_sow_timestamp, step3_additional_details_approved_timestamp)
        as step3_months_to_completed_since_onboarding_created,
    datediff(hour, step2_additional_details_provided_timestamp, step3_additional_details_approved_timestamp)
        as step3_hours_to_completed_since_previous_step,
    datediff(day, step2_additional_details_provided_timestamp, step3_additional_details_approved_timestamp)
        as step3_days_to_completed_since_previous_step,
    datediff(week, step2_additional_details_provided_timestamp, step3_additional_details_approved_timestamp)
        as step3_weeks_to_completed_since_previous_step,
    datediff(month, step2_additional_details_provided_timestamp, step3_additional_details_approved_timestamp)
        as step3_months_to_completed_since_previous_step,


    -- Step 3B employee provided compliance docs
    iff(onboarding_compliance_docs_status in ('AwaitingReview', 'ComplianceDocsRejected', 'ComplianceDocsApproved'), true, false)
        as step3b_has_compliance_docs_provided,

    -- Step 3C employee provided work eligibility details
    iff(onboarding_work_eligibility_status in ('WorkEligibilityRejected', 'WorkEligibilityApproved', 'OnHold', 'AwaitingReview'), true, false)
        as step3c_has_work_eligibility_details_provided,

    -- Step 3D employee provided payroll and compliance details
    iff(
        onboarding_payroll_and_compliance_details_status in (
            'AwaitingReview', 'PayrollComplianceDetailsApproved', 'PayrollComplianceDetailsRejected'
        ),
        true,
        false
    ) as step3d_has_payroll_and_compliance_details_provided,

    -- Step 4 - EA sent to employee
    iff(
        onboarding_ea_signing_status in ('EASigned', 'AwaitingEmployeeSignature', 'Paused') and ex_sent_ea_timestamp_last_attempt is not null,
        true,
        false
    ) as step4_is_employee_agreement_sent,
    iff(step4_is_employee_agreement_sent = true, ex_sent_ea_timestamp_last_attempt, null) as step4_employee_agreement_sent_timestamp,
    datediff(hour, step0_client_signed_sow_timestamp, step4_employee_agreement_sent_timestamp) as step4_hours_to_completed_since_onboarding_created,
    datediff(day, step0_client_signed_sow_timestamp, step4_employee_agreement_sent_timestamp) as step4_days_to_completed_since_onboarding_created,
    datediff(week, step0_client_signed_sow_timestamp, step4_employee_agreement_sent_timestamp) as step4_weeks_to_completed_since_onboarding_created,
    datediff(month, step0_client_signed_sow_timestamp, step4_employee_agreement_sent_timestamp) as step4_months_to_completed_since_onboarding_created,
    datediff(hour, step3_additional_details_approved_timestamp, step4_employee_agreement_sent_timestamp)
        as step4_hours_to_completed_since_previous_step,
    datediff(day, step3_additional_details_approved_timestamp, step4_employee_agreement_sent_timestamp)
        as step4_days_to_completed_since_previous_step,
    datediff(week, step3_additional_details_approved_timestamp, step4_employee_agreement_sent_timestamp)
        as step4_weeks_to_completed_since_previous_step,
    datediff(month, step3_additional_details_approved_timestamp, step4_employee_agreement_sent_timestamp)
        as step4_months_to_completed_since_previous_step,

    -- Step 5 - EA signed by employee
    iff(onboarding_ea_signing_status in ('EASigned') and employee_signed_ea_timestamp is not null, true, false)
        as step5_is_employee_agreement_signed_by_employee,
    iff(step5_is_employee_agreement_signed_by_employee = true, employee_signed_ea_timestamp, null)
        as step5_employee_agreement_signed_by_employee_timestamp,
    datediff(hour, step0_client_signed_sow_timestamp, step5_employee_agreement_signed_by_employee_timestamp)
        as step5_hours_to_completed_since_onboarding_created,
    datediff(day, step0_client_signed_sow_timestamp, step5_employee_agreement_signed_by_employee_timestamp)
        as step5_days_to_completed_since_onboarding_created,
    datediff(week, step0_client_signed_sow_timestamp, step5_employee_agreement_signed_by_employee_timestamp)
        as step5_weeks_to_completed_since_onboarding_created,
    datediff(month, step0_client_signed_sow_timestamp, step5_employee_agreement_signed_by_employee_timestamp)
        as step5_months_to_completed_since_onboarding_created,
    datediff(hour, step4_employee_agreement_sent_timestamp, step5_employee_agreement_signed_by_employee_timestamp)
        as step5_hours_to_completed_since_previous_step,
    datediff(day, step4_employee_agreement_sent_timestamp, step5_employee_agreement_signed_by_employee_timestamp)
        as step5_days_to_completed_since_previous_step,
    datediff(week, step4_employee_agreement_sent_timestamp, step5_employee_agreement_signed_by_employee_timestamp)
        as step5_weeks_to_completed_since_previous_step,
    datediff(month, step4_employee_agreement_sent_timestamp, step5_employee_agreement_signed_by_employee_timestamp)
        as step5_months_to_completed_since_previous_step,

    -- Step 6 - EA signed by employee
    iff(onboarding_ea_signing_status in ('EASigned') and deel_countersigned_ea_timestamp is not null, true, false)
        as step6_is_employee_agreement_countersigned_by_deel,
    iff(step6_is_employee_agreement_countersigned_by_deel = true, deel_countersigned_ea_timestamp, null)
        as step6_employee_agreement_countersigned_by_deel_timestamp,
    datediff(hour, step0_client_signed_sow_timestamp, step6_employee_agreement_countersigned_by_deel_timestamp)
        as step6_hours_to_completed_since_onboarding_created,
    datediff(day, step0_client_signed_sow_timestamp, step6_employee_agreement_countersigned_by_deel_timestamp)
        as step6_days_to_completed_since_onboarding_created,
    datediff(week, step0_client_signed_sow_timestamp, step6_employee_agreement_countersigned_by_deel_timestamp)
        as step6_weeks_to_completed_since_onboarding_created,
    datediff(month, step0_client_signed_sow_timestamp, step6_employee_agreement_countersigned_by_deel_timestamp)
        as step6_months_to_completed_since_onboarding_created,
    datediff(hour, step5_employee_agreement_signed_by_employee_timestamp, step6_employee_agreement_countersigned_by_deel_timestamp)
        as step6_hours_to_completed_since_previous_step,
    datediff(day, step5_employee_agreement_signed_by_employee_timestamp, step6_employee_agreement_countersigned_by_deel_timestamp)
        as step6_days_to_completed_since_previous_step,
    datediff(week, step5_employee_agreement_signed_by_employee_timestamp, step6_employee_agreement_countersigned_by_deel_timestamp)
        as step6_weeks_to_completed_since_previous_step,
    datediff(month, step5_employee_agreement_signed_by_employee_timestamp, step6_employee_agreement_countersigned_by_deel_timestamp)
        as step6_months_to_completed_since_previous_step,

    -- Cancelled
    current_step = 'Cancelled' as is_cancelled,
    cancelled_timestamp,
    datediff(hour, step0_client_signed_sow_timestamp, cancelled_timestamp) as hours_to_cancelled_since_onboarding_created,
    datediff(day, step0_client_signed_sow_timestamp, cancelled_timestamp) as days_to_cancelled_since_onboarding_created,
    datediff(week, step0_client_signed_sow_timestamp, cancelled_timestamp) as weeks_to_cancelled_since_onboarding_created,
    datediff(month, step0_client_signed_sow_timestamp, cancelled_timestamp) as months_to_cancelled_since_onboarding_created,

    -- Additional steps
    iff(awaiting_countersign_deposit_status = 'DepositPaid', true, false) as has_deposit_paid,
    iff(awaiting_countersign_bank_details_status = 'BankDetailsSubmitted', true, false) as has_bank_details_submitted,

    case
        when step1_has_employee_clicked_activation_link = false
            then 'Step 0 - Activation link sent to employee'
        when step2_has_additional_details_provided = false
            then 'Step 1 - Activation link clicked by employee'
        when step3_has_additional_details_approved = false
            then 'Step 2 - Additional details provided by employee'
        when step4_is_employee_agreement_sent = false
            then 'Step 3 - Additional details approved by employee'
        when step5_is_employee_agreement_signed_by_employee = false
            then 'Step 4 - EA sent'
        when step6_is_employee_agreement_countersigned_by_deel = false
            then 'Step 5 - EA signed by employee'
        when step6_is_employee_agreement_countersigned_by_deel = true
            then 'Step 6 - EA countersigned by Deel'
    end as last_completed_funnel_step,

    case
        when current_step = 'Cancelled' and step1_has_employee_clicked_activation_link = false
            then 'Step 1 - activation link not clicked'
        when current_step = 'Cancelled' and step2_has_additional_details_provided = false
            then 'Step 2 - EA additional details missing'
        when current_step = 'Cancelled' and step3_has_additional_details_approved = false
            then 'Step 3 - EA additional details not approved'
        when current_step = 'Cancelled' and step4_is_employee_agreement_sent = false
            then 'Step 4 - EA not sent'
        when current_step = 'Cancelled' and step5_is_employee_agreement_signed_by_employee = false
            then 'Step 5 - EA not signed by employee'
        when current_step = 'Cancelled' and step6_is_employee_agreement_countersigned_by_deel = false
            then 'Step 6 - EA not countersigned by Deel'
    end as cancellation_step

from
    {{ ref('base_eor_employee_onboarding_flows') }}
where
    created_at > '2022-08-27'
