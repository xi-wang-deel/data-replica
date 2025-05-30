view: fact_eor_employee_onboarding_flows {
  sql_table_name:
    -- if dev -- dev_analytics.eor.fact_eor_employee_onboarding_flows
    -- if prod -- analytics.eor.fact_eor_employee_onboarding_flows
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Costanza Ferraris' ;;
## Created date:05/29/25;;
## Updated date:05/29/25;;
## Description:'Fact table for employee onboarding flows, tracking various stages and metrics of the onboarding process.';;

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: onboarding_id {
      label: "Onboarding ID"
      primary_key: yes
      type: number
      sql: ${TABLE}.ONBOARDING_ID ;;
      description: "Unique identifier for the employee's onboarding flow."
    }

    dimension: eor_contract_id {
      label: "EOR Contract ID"
      type: number
      sql: ${TABLE}.EOR_CONTRACT_ID ;;
      description: "Identifier for the associated EOR contract."
    }

    dimension: last_actioner_email {
      group_label: "Onboarding Details"
      label: "Last Actioner Email"
      type: string
      sql: ${TABLE}.LAST_ACTIONER_EMAIL ;;
      description: "Email of the last user who performed an action on the onboarding flow."
    }

    dimension: employee_manager_link {
      group_label: "Onboarding Details"
      label: "Employee Manager Link"
      type: string
      sql: ${TABLE}.EMPLOYEE_MANAGER_LINK ;;
      description: "Link related to the employee's manager in the onboarding context."
    }

    dimension: invited_employee_email {
      group_label: "Onboarding Details"
      label: "Invited Employee Email"
      type: string
      sql: ${TABLE}.INVITED_EMPLOYEE_EMAIL ;;
      description: "Email address of the invited employee."
    }

    dimension: cancellation_actioner_email {
      group_label: "Onboarding Details"
      label: "Cancellation Actioner Email"
      type: string
      sql: ${TABLE}.CANCELLATION_ACTIONER_EMAIL ;;
      description: "Email of the user who initiated the cancellation of the onboarding flow."
    }

    dimension: cancellation_actioner_type {
      group_label: "Onboarding Details"
      label: "Cancellation Actioner Type"
      type: string
      sql: ${TABLE}.CANCELLATION_ACTIONER_TYPE ;;
      description: "Type of user who initiated the cancellation (e.g., employee, client, deel)."
    }

    dimension: work_eligibility_data_onhold_description {
      group_label: "Work Eligibility"
      label: "Work Eligibility Data Onhold Description"
      type: string
      sql: ${TABLE}.WORK_ELIGIBILITY_DATA_ONHOLD_DESCRIPTION ;;
      description: "Description when work eligibility data is on hold."
    }

    dimension: work_eligibility_data_onhold_eta_resume_date {
      group_label: "Work Eligibility"
      label: "Work Eligibility Data Onhold ETA Resume Date"
      type: string
      sql: ${TABLE}.WORK_ELIGIBILITY_DATA_ONHOLD_ETA_RESUME_DATE ;;
      description: "Estimated resume date for work eligibility data on hold."
    }

    dimension: work_eligibility_data_issue_key {
      group_label: "Work Eligibility"
      label: "Work Eligibility Data Issue Key"
      type: string
      sql: ${TABLE}.WORK_ELIGIBILITY_DATA_ISSUE_KEY ;;
      description: "Key for any issues related to work eligibility data."
    }

    dimension: work_eligibility_data_onhold_reason {
      group_label: "Work Eligibility"
      label: "Work Eligibility Data Onhold Reason"
      type: string
      sql: ${TABLE}.WORK_ELIGIBILITY_DATA_ONHOLD_REASON ;;
      description: "Reason why work eligibility data is on hold."
    }

    dimension: work_eligibility_data_issue_url {
      group_label: "Work Eligibility"
      label: "Work Eligibility Data Issue URL"
      type: string
      sql: ${TABLE}.WORK_ELIGIBILITY_DATA_ISSUE_URL ;;
      description: "URL for any issues related to work eligibility data."
    }

    dimension: onboarding_checklist_items_done {
      group_label: "Onboarding Status"
      label: "Onboarding Checklist Items Done"
      type: string
      sql: ${TABLE}.ONBOARDING_CHECKLIST_ITEMS_DONE ;;
      description: "List of onboarding checklist items that have been completed."
    }

    dimension: awaiting_countersign_deposit_status {
      group_label: "Onboarding Status"
      label: "Awaiting Countersign Deposit Status"
      type: string
      sql: ${TABLE}.AWAITING_COUNTERSIGN_DEPOSIT_STATUS ;;
      description: "Status of the deposit awaiting countersignature."
    }

    dimension: awaiting_countersign_bank_details_status {
      group_label: "Onboarding Status"
      label: "Awaiting Countersign Bank Details Status"
      type: string
      sql: ${TABLE}.AWAITING_COUNTERSIGN_BANK_DETAILS_STATUS ;;
      description: "Status of bank details awaiting countersignature."
    }

    dimension: active_employment_info_update_status {
      group_label: "Onboarding Status"
      label: "Active Employment Info Update Status"
      type: string
      sql: ${TABLE}.ACTIVE_EMPLOYMENT_INFO_UPDATE_STATUS ;;
      description: "Current status of employment information updates."
    }

    dimension: active_missing_onboarding_data_status {
      group_label: "Onboarding Status"
      label: "Active Missing Onboarding Data Status"
      type: string
      sql: ${TABLE}.ACTIVE_MISSING_ONBOARDING_DATA_STATUS ;;
      description: "Current status of missing onboarding data."
    }

    dimension: onboarding_ea_signing_status {
      group_label: "Onboarding Status"
      label: "Onboarding EA Signing Status"
      type: string
      sql: ${TABLE}.ONBOARDING_EA_SIGNING_STATUS ;;
      description: "Status of the Employee Agreement (EA) signing process."
    }

    dimension: onboarding_ea_additional_details_status {
      group_label: "Onboarding Status"
      label: "Onboarding EA Additional Details Status"
      type: string
      sql: ${TABLE}.ONBOARDING_EA_ADDITIONAL_DETAILS_STATUS ;;
      description: "Status of additional details for the Employee Agreement (EA)."
    }

    dimension: onboarding_ea_general_status {
      group_label: "Onboarding Status"
      label: "Onboarding EA General Status"
      type: string
      sql: ${TABLE}.ONBOARDING_EA_GENERAL_STATUS ;;
      description: "General status of the Employee Agreement (EA)."
    }

    dimension: active_compliance_docs_status {
      group_label: "Onboarding Status"
      label: "Active Compliance Docs Status"
      type: string
      sql: ${TABLE}.ACTIVE_COMPLIANCE_DOCS_STATUS ;;
      description: "Current status of compliance documents."
    }

    dimension: active_payroll_info_update_status {
      group_label: "Onboarding Status"
      label: "Active Payroll Info Update Status"
      type: string
      sql: ${TABLE}.ACTIVE_PAYROLL_INFO_UPDATE_STATUS ;;
      description: "Current status of payroll information updates."
    }

    dimension: onboarding_compliance_docs_status {
      group_label: "Onboarding Status"
      label: "Onboarding Compliance Docs Status"
      type: string
      sql: ${TABLE}.ONBOARDING_COMPLIANCE_DOCS_STATUS ;;
      description: "Overall status of compliance documents in onboarding."
    }

    dimension: aged_or_expired_category {
      group_label: "Onboarding Status"
      label: "Aged or Expired Category"
      type: string
      sql: ${TABLE}.AGED_OR_EXPIRED_CATEGORY ;;
      description: "Category indicating if the onboarding flow is aged or expired."
    }

    dimension: current_step {
      group_label: "Onboarding Status"
      label: "Current Onboarding Step"
      type: string
      sql: ${TABLE}.CURRENT_STEP ;;
      description: "The current step in the onboarding flow."
    }

    dimension: awaiting_countersign_affiliate_status {
      group_label: "Onboarding Status"
      label: "Awaiting Countersign Affiliate Status"
      type: string
      sql: ${TABLE}.AWAITING_COUNTERSIGN_AFFILIATE_STATUS ;;
      description: "Status of affiliate countersignature."
    }

    dimension: onboarding_payroll_and_compliance_details_status {
      group_label: "Onboarding Status"
      label: "Onboarding Payroll and Compliance Details Status"
      type: string
      sql: ${TABLE}.ONBOARDING_PAYROLL_AND_COMPLIANCE_DETAILS_STATUS ;;
      description: "Overall status of payroll and compliance details in onboarding."
    }

    dimension: onboarding_work_eligibility_status {
      group_label: "Onboarding Status"
      label: "Onboarding Work Eligibility Status"
      type: string
      sql: ${TABLE}.ONBOARDING_WORK_ELIGIBILITY_STATUS ;;
      description: "Overall status of work eligibility in onboarding."
    }

    dimension: ea_auto_send_errors {
      group_label: "Errors and Issues"
      label: "EA Auto Send Errors"
      type: string
      sql: ${TABLE}.EA_AUTO_SEND_ERRORS ;;
      description: "Errors encountered during automatic sending of Employee Agreements."
    }

    dimension: ea_auto_send_error_title {
      group_label: "Errors and Issues"
      label: "EA Auto Send Error Title"
      type: string
      sql: ${TABLE}.EA_AUTO_SEND_ERROR_TITLE ;;
      description: "Title of errors encountered during automatic sending of Employee Agreements."
    }

    dimension: ea_auto_send_error_type {
      group_label: "Errors and Issues"
      label: "EA Auto Send Error Type"
      type: string
      sql: ${TABLE}.EA_AUTO_SEND_ERROR_TYPE ;;
      description: "Type of errors encountered during automatic sending of Employee Agreements."
    }

    dimension: ea_signing_paused_reason {
      group_label: "Errors and Issues"
      label: "EA Signing Paused Reason"
      type: string
      sql: ${TABLE}.EA_SIGNING_PAUSED_REASON ;;
      description: "Reason why Employee Agreement signing was paused."
    }

    dimension: is_ea_countersigned {
      group_label: "Boolean Flags"
      label: "Is EA Countersigned"
      type: yesno
      sql: ${TABLE}.IS_EA_COUNTERSIGNED ;;
      description: "Indicates if the Employee Agreement has been countersigned."
    }

    dimension: is_completed {
      group_label: "Boolean Flags"
      label: "Is Onboarding Completed"
      type: yesno
      sql: ${TABLE}.IS_COMPLETED ;;
      description: "Indicates if the entire onboarding process is completed."
    }

    dimension: is_actionable_by_deel {
      group_label: "Boolean Flags"
      label: "Is Actionable by Deel"
      type: yesno
      sql: ${TABLE}.IS_ACTIONABLE_BY_DEEL ;;
      description: "Indicates if the current onboarding state requires action from Deel."
    }

    dimension: has_compliance_docs_provided {
      group_label: "Boolean Flags"
      label: "Has Compliance Docs Provided"
      type: yesno
      sql: ${TABLE}.HAS_COMPLIANCE_DOCS_PROVIDED ;;
      description: "Indicates if compliance documents have been provided by the employee."
    }

    dimension: has_additional_info_provided {
      group_label: "Boolean Flags"
      label: "Has Additional Info Provided"
      type: yesno
      sql: ${TABLE}.HAS_ADDITIONAL_INFO_PROVIDED ;;
      description: "Indicates if additional information has been provided by the employee."
    }

    dimension: has_more_than_one_employee_agreement_sent {
      group_label: "Boolean Flags"
      label: "Has More Than One EA Sent"
      type: yesno
      sql: ${TABLE}.HAS_MORE_THAN_ONE_EMPLOYEE_AGREEMENT_SENT ;;
      description: "Indicates if more than one Employee Agreement has been sent."
    }

    dimension: is_active_actionable_by_deel {
      group_label: "Boolean Flags"
      label: "Is Active Actionable by Deel"
      type: yesno
      sql: ${TABLE}.IS_ACTIVE_ACTIONABLE_BY_DEEL ;;
      description: "Indicates if the current active onboarding state requires action from Deel."
    }

    dimension: has_work_eligibility_provided {
      group_label: "Boolean Flags"
      label: "Has Work Eligibility Provided"
      type: yesno
      sql: ${TABLE}.HAS_WORK_ELIGIBILITY_PROVIDED ;;
      description: "Indicates if work eligibility details have been provided by the employee."
    }

    dimension: is_ea_signed_by_employee {
      group_label: "Boolean Flags"
      label: "Is EA Signed by Employee"
      type: yesno
      sql: ${TABLE}.IS_EA_SIGNED_BY_EMPLOYEE ;;
      description: "Indicates if the Employee Agreement has been signed by the employee."
    }

    dimension: has_payroll_and_compliance_details_provided {
      group_label: "Boolean Flags"
      label: "Has Payroll and Compliance Details Provided"
      type: yesno
      sql: ${TABLE}.HAS_PAYROLL_AND_COMPLIANCE_DETAILS_PROVIDED ;;
      description: "Indicates if payroll and compliance details have been provided."
    }

    dimension: is_aged_or_expired {
      group_label: "Boolean Flags"
      label: "Is Aged or Expired"
      type: yesno
      sql: ${TABLE}.IS_AGED_OR_EXPIRED ;;
      description: "Indicates if the onboarding flow has become aged or expired."
    }

    dimension: is_not_invited {
      group_label: "Boolean Flags"
      label: "Is Not Invited"
      type: yesno
      sql: ${TABLE}.IS_NOT_INVITED ;;
      description: "Indicates if the employee has not been invited to onboarding."
    }

    dimension: number_of_compliance_docs_rejections {
      group_label: "Rejection Counts"
      label: "Number of Compliance Docs Rejections"
      type: number
      sql: ${TABLE}.NUMBER_OF_COMPLIANCE_DOCS_REJECTIONS ;;
      description: "Count of times compliance documents were rejected."
    }

    dimension: number_of_work_eligibility_rejections {
      group_label: "Rejection Counts"
      label: "Number of Work Eligibility Rejections"
      type: number
      sql: ${TABLE}.NUMBER_OF_WORK_ELIGIBILITY_REJECTIONS ;;
      description: "Count of times work eligibility details were rejected."
    }

    dimension: number_of_payroll_details_rejections {
      group_label: "Rejection Counts"
      label: "Number of Payroll Details Rejections"
      type: number
      sql: ${TABLE}.NUMBER_OF_PAYROLL_DETAILS_REJECTIONS ;;
      description: "Count of times payroll details were rejected."
    }

    dimension: number_of_employee_agreements_sent {
      group_label: "Rejection Counts"
      label: "Number of Employee Agreements Sent"
      type: number
      sql: ${TABLE}.NUMBER_OF_EMPLOYEE_AGREEMENTS_SENT ;;
      description: "Count of Employee Agreements sent."
    }

    dimension: number_of_additional_details_rejections {
      group_label: "Rejection Counts"
      label: "Number of Additional Details Rejections"
      type: number
      sql: ${TABLE}.NUMBER_OF_ADDITIONAL_DETAILS_REJECTIONS ;;
      description: "Count of times additional details were rejected."
    }

    dimension: number_of_total_rejections {
      group_label: "Rejection Counts"
      label: "Number of Total Rejections"
      type: number
      sql: ${TABLE}.NUMBER_OF_TOTAL_REJECTIONS ;;
      description: "Total count of all rejections during onboarding."
    }

    dimension: onboarding_duration_business_days {
      group_label: "Durations"
      label: "Onboarding Duration (Business Days)"
      type: number
      sql: ${TABLE}.ONBOARDING_DURATION_BUSINESS_DAYS ;;
      description: "Total duration of onboarding in business days."
    }

    dimension: onboarding_duration_days {
      group_label: "Durations"
      label: "Onboarding Duration (Calendar Days)"
      type: number
      sql: ${TABLE}.ONBOARDING_DURATION_DAYS ;;
      description: "Total duration of onboarding in calendar days."
    }

    # All TIMESTAMP_TZ columns become dimension_group with `timeframes: [time, date, week, month]`
    dimension_group: employee_provided_work_eligibility_details_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Work Eligibility Provided Last Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_PROVIDED_WORK_ELIGIBILITY_DETAILS_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when employee provided work eligibility details."
    }

    dimension_group: ex_approved_compliance_docs_timestamp {
      group_label: "Timestamps"
      label: "EX Approved Compliance Docs Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month,
      ]
      sql: ${TABLE}.EX_APPROVED_COMPLIANCE_DOCS_TIMESTAMP ;;
      description: "Timestamp when compliance documents were approved by EX."
    }

    dimension_group: active_ex_approved_employment_info_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Active EX Approved Employment Info Last Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.ACTIVE_EX_APPROVED_EMPLOYMENT_INFO_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when employment info was actively approved by EX."
    }

    dimension_group: ex_approved_payroll_compliance_details_timestamp {
      group_label: "Timestamps"
      label: "EX Approved Payroll Compliance Details Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EX_APPROVED_PAYROLL_COMPLIANCE_DETAILS_TIMESTAMP ;;
      description: "Timestamp when payroll compliance details were approved by EX."
    }

    dimension_group: deel_countersigned_ea_timestamp {
      group_label: "Timestamps"
      label: "Deel Countersigned EA Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.DEEL_COUNTERSIGNED_EA_TIMESTAMP ;;
      description: "Timestamp when Deel countersigned the Employee Agreement."
    }

    dimension_group: ex_rejected_additon_info_timestamp {
      group_label: "Timestamps"
      label: "EX Rejected Additional Info Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EX_REJECTED_ADDITONAL_INFO_TIMESTAMP ;;
      description: "Timestamp when additional information was rejected by EX."
    }

    dimension_group: ex_sent_ea_timestamp_first_attempt {
      group_label: "Timestamps"
      label: "EX Sent EA First Attempt Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EX_SENT_EA_TIMESTAMP_FIRST_ATTEMPT ;;
      description: "Timestamp of the first attempt when EX sent the Employee Agreement."
    }

    dimension_group: employee_onboarded_timestamp {
      group_label: "Timestamps"
      label: "Employee Onboarded Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_ONBOARDED_TIMESTAMP ;;
      description: "Timestamp when the employee was marked as fully onboarded."
    }

    dimension_group: all_docs_approved_waiting_for_ea_countersign_timestamp {
      group_label: "Timestamps"
      label: "All Docs Approved Waiting for EA Countersign Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.ALL_DOCS_APPROVED_WAITING_FOR_EA_COUNTERSIGN_TIMESTAMP ;;
      description: "Timestamp when all documents were approved, awaiting EA countersignature."
    }

    dimension_group: employee_provided_work_eligibility_details_timestamp_first_attempt {
      group_label: "Timestamps"
      label: "Work Eligibility Provided First Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_PROVIDED_WORK_ELIGIBILITY_DETAILS_TIMESTAMP_FIRST_ATTEMPT ;;
      description: "Timestamp of the first attempt when employee provided work eligibility details."
    }

    dimension_group: employee_provided_additional_info_timestamp_first_attempt {
      group_label: "Timestamps"
      label: "Additional Info Provided First Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_PROVIDED_ADDITIONAL_INFO_TIMESTAMP_FIRST_ATTEMPT ;;
      description: "Timestamp of the first attempt when employee provided additional information."
    }

    dimension_group: employee_provided_bank_details_timestamp_first_attempt {
      group_label: "Timestamps"
      label: "Bank Details Provided First Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_PROVIDED_BANK_DETAILS_TIMESTAMP_FIRST_ATTEMPT ;;
      description: "Timestamp of the first attempt when employee provided bank details."
    }

    dimension_group: active_employee_updated_payroll_info_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Active Employee Updated Payroll Info Last Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.ACTIVE_EMPLOYEE_UPDATED_PAYROLL_INFO_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when employee actively updated payroll info."
    }

    dimension_group: employee_provided_compliance_docs_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Compliance Docs Provided Last Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when employee provided compliance documents."
    }

    dimension_group: ex_rejected_payroll_compliance_details_timestamp {
      group_label: "Timestamps"
      label: "EX Rejected Payroll Compliance Details Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EX_REJECTED_PAYROLL_COMPLIANCE_DETAILS_TIMESTAMP ;;
      description: "Timestamp when payroll compliance details were rejected by EX."
    }

    dimension_group: employee_provided_payroll_compliance_details_timestamp_first_attempt {
      group_label: "Timestamps"
      label: "Payroll Compliance Details Provided First Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_PROVIDED_PAYROLL_COMPLIANCE_DETAILS_TIMESTAMP_FIRST_ATTEMPT ;;
      description: "Timestamp of the first attempt when employee provided payroll compliance details."
    }

    dimension_group: employee_clicked_activation_link_timestamp {
      group_label: "Timestamps"
      label: "Employee Clicked Activation Link Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_CLICKED_ACTIVATION_LINK_TIMESTAMP ;;
      description: "Timestamp when the employee clicked the activation link."
    }

    dimension_group: ea_signing_paused_timestamp {
      group_label: "Timestamps"
      label: "EA Signing Paused Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EA_SIGNING_PAUSED_TIMESTAMP ;;
      description: "Timestamp when Employee Agreement signing was paused."
    }

    dimension_group: ex_approved_additon_info_timestamp {
      group_label: "Timestamps"
      label: "EX Approved Additional Info Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EX_APPROVED_ADDITONAL_INFO_TIMESTAMP ;;
      description: "Timestamp when additional information was approved by EX."
    }

    dimension_group: employee_provided_compliance_docs_timestamp_first_attempt {
      group_label: "Timestamps"
      label: "Compliance Docs Provided First Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_TIMESTAMP_FIRST_ATTEMPT ;;
      description: "Timestamp of the first attempt when employee provided compliance documents."
    }

    dimension_group: active_employee_provided_mising_data_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Active Employee Provided Missing Data Last Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.ACTIVE_EMPLOYEE_PROVIDED_MISING_DATA_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when employee actively provided missing data."
    }

    dimension_group: employee_provided_payroll_compliance_details_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Payroll Compliance Details Provided Last Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_PROVIDED_PAYROLL_COMPLIANCE_DETAILS_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when employee provided payroll compliance details."
    }

    dimension_group: created_at {
      group_label: "Timestamps"
      label: "Created At"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.CREATED_AT ;;
      description: "Timestamp when the onboarding flow was created."
    }

    dimension_group: active_employee_updated_employment_info_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Active Employee Updated Employment Info Last Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.ACTIVE_EMPLOYEE_UPDATED_EMPLOYMENT_INFO_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when employee actively updated employment info."
    }

    dimension_group: active_ex_approved_compliance_docs_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Active EX Approved Compliance Docs Last Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.ACTIVE_EX_APPROVED_COMPLIANCE_DOCS_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when compliance docs were actively approved by EX."
    }

    dimension_group: active_ex_approved_payroll_info_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Active EX Approved Payroll Info Last Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.ACTIVE_EX_APPROVED_PAYROLL_INFO_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when payroll info was actively approved by EX."
    }

    dimension_group: updated_at {
      group_label: "Timestamps"
      label: "Updated At"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.UPDATED_AT ;;
      description: "Timestamp of the last update to the onboarding flow."
    }

    dimension_group: active_employee_provided_compliance_docs_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Active Employee Provided Compliance Docs Last Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.ACTIVE_EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when employee actively provided compliance documents."
    }

    dimension_group: ex_rejected_compliance_docs_timestamp {
      group_label: "Timestamps"
      label: "EX Rejected Compliance Docs Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EX_REJECTED_COMPLIANCE_DOCS_TIMESTAMP ;;
      description: "Timestamp when compliance documents were rejected by EX."
    }

    dimension_group: work_eligibility_put_onhold_timestamp {
      group_label: "Timestamps"
      label: "Work Eligibility Put Onhold Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.WORK_ELIGIBILITY_PUT_ONHOLD_TIMESTAMP ;;
      description: "Timestamp when work eligibility data was put on hold."
    }

    dimension_group: active_ex_approved_mising_data_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Active EX Approved Missing Data Last Attempt"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.ACTIVE_EX_APPROVED_MISING_DATA_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when missing data was actively approved by EX."
    }

    dimension_group: ex_approved_work_eligibility_details_timestamp {
      group_label: "Timestamps"
      label: "EX Approved Work Eligibility Details Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EX_APPROVED_WORK_ELIGIBILITY_DETAILS_TIMESTAMP ;;
      description: "Timestamp when work eligibility details were approved by EX."
    }

    dimension_group: ex_rejected_work_eligibility_details_timestamp {
      group_label: "Timestamps"
      label: "EX Rejected Work Eligibility Details Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EX_REJECTED_WORK_ELIGIBILITY_DETAILS_TIMESTAMP ;;
      description: "Timestamp when work eligibility details were rejected by EX."
    }

    dimension_group: cancelled_timestamp {
      group_label: "Timestamps"
      label: "Cancelled Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.CANCELLED_TIMESTAMP ;;
      description: "Timestamp when the onboarding flow was cancelled."
    }

    dimension_group: deposit_marked_as_paid_timestamp {
      group_label: "Timestamps"
      label: "Deposit Marked as Paid Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.DEPOSIT_MARKED_AS_PAID_TIMESTAMP ;;
      description: "Timestamp when the deposit was marked as paid."
    }

    dimension_group: employee_signed_ea_timestamp {
      group_label: "Timestamps"
      label: "Employee Signed EA Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_SIGNED_EA_TIMESTAMP ;;
      description: "Timestamp when the employee signed the Employee Agreement."
    }

    dimension_group: ex_sent_ea_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "EX Sent EA Last Attempt Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EX_SENT_EA_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when EX sent the Employee Agreement."
    }

    dimension_group: employee_provided_bank_details_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Bank Details Provided Last Attempt Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_PROVIDED_BANK_DETAILS_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when employee provided bank details."
    }

    dimension_group: employee_provided_additional_info_timestamp_last_attempt {
      group_label: "Timestamps"
      label: "Additional Info Provided Last Attempt Timestamp"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.EMPLOYEE_PROVIDED_ADDITIONAL_INFO_TIMESTAMP_LAST_ATTEMPT ;;
      description: "Timestamp of the last attempt when employee provided additional information."
    }

    dimension: duration_hours_since_awaiting_compliance_docs_submit {
      group_label: "Durations (Hours)"
      label: "Hours Since Awaiting Compliance Docs Submit"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_AWAITING_COMPLIANCE_DOCS_SUBMIT ;;
      description: "Duration in hours since waiting for compliance documents submission."
    }

    dimension: active_duration_business_hours_since_employee_updated_payroll_info_last_attempt {
      group_label: "Durations (Business Hours)"
      label: "Active Business Hours Since Employee Updated Payroll Info Last Attempt"
      type: number
      sql: ${TABLE}.ACTIVE_DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_UPDATED_PAYROLL_INFO_LAST_ATTEMPT ;;
      description: "Active duration in business hours since the last attempt employee updated payroll info."
    }

    dimension: duration_hours_since_compliance_docs_rejected {
      group_label: "Durations (Hours)"
      label: "Hours Since Compliance Docs Rejected"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_COMPLIANCE_DOCS_REJECTED ;;
      description: "Duration in hours since compliance documents were rejected."
    }

    dimension: duration_hours_since_last_onboarding_update {
      group_label: "Durations (Hours)"
      label: "Hours Since Last Onboarding Update"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_LAST_ONBOARDING_UPDATE ;;
      description: "Duration in hours since the last update to the onboarding flow."
    }

    dimension: active_duration_business_hours_since_employee_updated_employment_info_last_attempt {
      group_label: "Durations (Business Hours)"
      label: "Active Business Hours Since Employee Updated Employment Info Last Attempt"
      type: number
      sql: ${TABLE}.ACTIVE_DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_UPDATED_EMPLOYMENT_INFO_LAST_ATTEMPT ;;
      description: "Active duration in business hours since the last attempt employee updated employment info."
    }

    dimension: duration_hours_since_employee_provided_additional_info_last_attempt {
      group_label: "Durations (Hours)"
      label: "Hours Since Employee Provided Additional Info Last Attempt"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_ADDITIONAL_INFO_LAST_ATTEMPT ;;
      description: "Duration in hours since the last attempt employee provided additional information."
    }

    dimension: active_duration_hours_since_employee_provided_mising_data_last_attempt {
      group_label: "Durations (Hours)"
      label: "Active Hours Since Employee Provided Missing Data Last Attempt"
      type: number
      sql: ${TABLE}.ACTIVE_DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_MISING_DATA_LAST_ATTEMPT ;;
      description: "Active duration in hours since the last attempt employee provided missing data."
    }

    dimension: duration_hours_since_awaiting_work_eligibility_submit {
      group_label: "Durations (Hours)"
      label: "Hours Since Awaiting Work Eligibility Submit"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_AWAITING_WORK_ELIGIBILITY_SUBMIT ;;
      description: "Duration in hours since waiting for work eligibility submission."
    }

    dimension: duration_hours_since_ex_sent_ea_last_attempt {
      group_label: "Durations (Hours)"
      label: "Hours Since EX Sent EA Last Attempt"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_EX_SENT_EA_LAST_ATTEMPT ;;
      description: "Duration in hours since the last attempt EX sent the Employee Agreement."
    }

    dimension: duration_hours_since_awaiting_to_send_employee_agreement_last_attempt {
      group_label: "Durations (Hours)"
      label: "Hours Since Awaiting to Send EA Last Attempt"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_AWAITING_TO_SEND_EMPLOYEE_AGREEMENT_LAST_ATTEMPT ;;
      description: "Duration in hours since the last attempt waiting to send the Employee Agreement."
    }

    dimension: duration_business_hours_since_oldest_event_actionable_by_deel {
      group_label: "Durations (Business Hours)"
      label: "Business Hours Since Oldest Event Actionable by Deel"
      type: number
      sql: ${TABLE}.DURATION_BUSINESS_HOURS_SINCE_OLDEST_EVENT_ACTIONABLE_BY_DEEL ;;
      description: "Duration in business hours since the oldest event that is actionable by Deel."
    }

    dimension: duration_hours_since_welcome_email_sent {
      group_label: "Durations (Hours)"
      label: "Hours Since Welcome Email Sent"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_WELCOME_EMAIL_SENT ;;
      description: "Duration in hours since the welcome email was sent."
    }

    dimension: ea_signing_paused_estimated_resume_date {
      group_label: "Dates"
      label: "EA Signing Paused Estimated Resume Date"
      type: date
      sql: ${TABLE}.EA_SIGNING_PAUSED_ESTIMATED_RESUME_DATE ;;
      description: "Estimated resume date if Employee Agreement signing was paused."
    }

    dimension: duration_business_hours_since_employee_provided_additional_info_last_attempt {
      group_label: "Durations (Business Hours)"
      label: "Business Hours Since Employee Provided Additional Info Last Attempt"
      type: number
      sql: ${TABLE}.DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_PROVIDED_ADDITIONAL_INFO_LAST_ATTEMPT ;;
      description: "Duration in business hours since the last attempt employee provided additional information."
    }

    dimension: duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt {
      group_label: "Durations (Business Hours)"
      label: "Business Hours Since Employee Provided Work Eligibility Details Last Attempt"
      type: number
      sql: ${TABLE}.DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_PROVIDED_WORK_ELIGIBILITY_DETAILS_LAST_ATTEMPT ;;
      description: "Duration in business hours since the last attempt employee provided work eligibility details."
    }

    dimension: duration_hours_since_additional_info_rejected {
      group_label: "Durations (Hours)"
      label: "Hours Since Additional Info Rejected"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_ADDITIONAL_INFO_REJECTED ;;
      description: "Duration in hours since additional information was rejected."
    }

    dimension: duration_hours_since_employee_provided_work_eligibility_details_last_attempt {
      group_label: "Durations (Hours)"
      label: "Hours Since Employee Provided Work Eligibility Details Last Attempt"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_WORK_ELIGIBILITY_DETAILS_LAST_ATTEMPT ;;
      description: "Duration in hours since the last attempt employee provided work eligibility details."
    }

    dimension: duration_business_hours_since_last_onboarding_update {
      group_label: "Durations (Business Hours)"
      label: "Business Hours Since Last Onboarding Update"
      type: number
      sql: ${TABLE}.DURATION_BUSINESS_HOURS_SINCE_LAST_ONBOARDING_UPDATE ;;
      description: "Duration in business hours since the last update to the onboarding flow."
    }

    dimension: duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt {
      group_label: "Durations (Business Hours)"
      label: "Business Hours Since Awaiting to Send EA Last Attempt"
      type: number
      sql: ${TABLE}.DURATION_BUSINESS_HOURS_SINCE_AWAITING_TO_SEND_EMPLOYEE_AGREEMENT_LAST_ATTEMPT ;;
      description: "Duration in business hours since the last attempt waiting to send the Employee Agreement."
    }

    dimension: duration_hours_since_ea_signing_paused {
      group_label: "Durations (Hours)"
      label: "Hours Since EA Signing Paused"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_EA_SIGNING_PAUSED ;;
      description: "Duration in hours since Employee Agreement signing was paused."
    }

    dimension: duration_hours_since_work_eligibility_put_onhold {
      group_label: "Durations (Hours)"
      label: "Hours Since Work Eligibility Put Onhold"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_WORK_ELIGIBILITY_PUT_ONHOLD ;;
      description: "Duration in hours since work eligibility data was put on hold."
    }

    dimension: duration_hours_since_work_eligibility_rejected {
      group_label: "Durations (Hours)"
      label: "Hours Since Work Eligibility Rejected"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_WORK_ELIGIBILITY_REJECTED ;;
      description: "Duration in hours since work eligibility was rejected."
    }

    dimension: active_duration_hours_since_employee_updated_employment_info_last_attempt {
      group_label: "Durations (Hours)"
      label: "Active Hours Since Employee Updated Employment Info Last Attempt"
      type: number
      sql: ${TABLE}.ACTIVE_DURATION_HOURS_SINCE_EMPLOYEE_UPDATED_EMPLOYMENT_INFO_LAST_ATTEMPT ;;
      description: "Active duration in hours since the last attempt employee updated employment info."
    }

    dimension: active_duration_hours_since_employee_updated_payroll_info_last_attempt {
      group_label: "Durations (Hours)"
      label: "Active Hours Since Employee Updated Payroll Info Last Attempt"
      type: number
      sql: ${TABLE}.ACTIVE_DURATION_HOURS_SINCE_EMPLOYEE_UPDATED_PAYROLL_INFO_LAST_ATTEMPT ;;
      description: "Active duration in hours since the last attempt employee updated payroll info."
    }

    dimension: active_duration_business_hours_since_employee_provided_compliance_docs_last_attempt {
      group_label: "Durations (Business Hours)"
      label: "Active Business Hours Since Employee Provided Compliance Docs Last Attempt"
      type: number
      sql: ${TABLE}.ACTIVE_DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_LAST_ATTEMPT ;;
      description: "Active duration in business hours since the last attempt employee provided compliance docs."
    }

    dimension: active_duration_business_hours_since_oldest_event_actionable_by_deel {
      group_label: "Durations (Business Hours)"
      label: "Active Business Hours Since Oldest Event Actionable by Deel"
      type: number
      sql: ${TABLE}.ACTIVE_DURATION_BUSINESS_HOURS_SINCE_OLDEST_EVENT_ACTIONABLE_BY_DEEL ;;
      description: "Active duration in business hours since the oldest event that is actionable by Deel."
    }

    dimension: duration_hours_since_payroll_and_compliance_details_rejected {
      group_label: "Durations (Hours)"
      label: "Hours Since Payroll and Compliance Details Rejected"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_PAYROLL_AND_COMPLIANCE_DETAILS_REJECTED ;;
      description: "Duration in hours since payroll and compliance details were rejected."
    }

    dimension: duration_hours_since_employee_provided_payroll_compliance_details_last_attempt {
      group_label: "Durations (Hours)"
      label: "Hours Since Employee Provided Payroll Compliance Details Last Attempt"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_PAYROLL_COMPLIANCE_DETAILS_LAST_ATTEMPT ;;
      description: "Duration in hours since the last attempt employee provided payroll compliance details."
    }

    dimension: duration_hours_since_awaiting_additional_info_submit {
      group_label: "Durations (Hours)"
      label: "Hours Since Awaiting Additional Info Submit"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_AWAITING_ADDITIONAL_INFO_SUBMIT ;;
      description: "Duration in hours since waiting for additional information submission."
    }

    dimension: duration_business_hours_since_employee_provided_compliance_docs_last_attempt {
      group_label: "Durations (Business Hours)"
      label: "Business Hours Since Employee Provided Compliance Docs Last Attempt"
      type: number
      sql: ${TABLE}.DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_LAST_ATTEMPT ;;
      description: "Duration in business hours since the last attempt employee provided compliance documents."
    }

    dimension: active_duration_hours_since_oldest_event_actionable_by_deel {
      group_label: "Durations (Hours)"
      label: "Active Hours Since Oldest Event Actionable by Deel"
      type: number
      sql: ${TABLE}.ACTIVE_DURATION_HOURS_SINCE_OLDEST_EVENT_ACTIONABLE_BY_DEEL ;;
      description: "Active duration in hours since the oldest event that is actionable by Deel."
    }

    dimension: active_duration_hours_since_employee_provided_compliance_docs_last_attempt {
      group_label: "Durations (Hours)"
      label: "Active Hours Since Employee Provided Compliance Docs Last Attempt"
      type: number
      sql: ${TABLE}.ACTIVE_DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_LAST_ATTEMPT ;;
      description: "Active duration in hours since the last attempt employee provided compliance documents."
    }

    dimension: duration_hours_since_employee_provided_compliance_docs_last_attempt {
      group_label: "Durations (Hours)"
      label: "Hours Since Employee Provided Compliance Docs Last Attempt"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_LAST_ATTEMPT ;;
      description: "Duration in hours since the last attempt employee provided compliance documents."
    }

    dimension: duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt {
      group_label: "Durations (Business Hours)"
      label: "Business Hours Since Employee Provided Payroll Compliance Details Last Attempt"
      type: number
      sql: ${TABLE}.DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_PROVIDED_PAYROLL_COMPLIANCE_DETAILS_LAST_ATTEMPT ;;
      description: "Duration in business hours since the last attempt employee provided payroll compliance details."
    }

    dimension: duration_hours_since_awaiting_payroll_and_compliance_details_submit {
      group_label: "Durations (Hours)"
      label: "Hours Since Awaiting Payroll and Compliance Details Submit"
      type: number
      sql: ${TABLE}.DURATION_HOURS_SINCE_AWAITING_PAYROLL_AND_COMPLIANCE_DETAILS_SUBMIT ;;
      description: "Duration in hours since waiting for payroll and compliance details submission."
    }

  }
