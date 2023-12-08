view: fact_eor_employee_onboarding_flows {
  sql_table_name: "DBT_EOR"."FACT_EOR_EMPLOYEE_ONBOARDING_FLOWS"
    ;;

  dimension: awaiting_countersign_affiliate_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."AWAITING_COUNTERSIGN_AFFILIATE_STATUS" ;;
  }

  dimension: awaiting_countersign_bank_details_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."AWAITING_COUNTERSIGN_BANK_DETAILS_STATUS" ;;
  }

  dimension: awaiting_countersign_deposit_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."AWAITING_COUNTERSIGN_DEPOSIT_STATUS" ;;
  }

  dimension_group: created {
    type: time
    group_label: "Timestamps"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: current_step {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."CURRENT_STEP" ;;
  }

  dimension: employee_manager_link {
    type: string
    sql: ${TABLE}."EMPLOYEE_MANAGER_LINK" ;;
    html: <a href={{ value }} target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.deel.com" height=16 width=16>Go to Employee Manager</a> ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: is_completed {
    type: string
    sql: ${TABLE}."IS_COMPLETED" ;;
  }

  dimension: onboarding_compliance_docs_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."ONBOARDING_COMPLIANCE_DOCS_STATUS" ;;
  }

  dimension: onboarding_ea_additional_details_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."ONBOARDING_EA_ADDITIONAL_DETAILS_STATUS" ;;
  }

  dimension: onboarding_ea_general_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."ONBOARDING_EA_GENERAL_STATUS" ;;
  }

  dimension: onboarding_ea_signing_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."ONBOARDING_EA_SIGNING_STATUS" ;;
  }

  dimension: active_compliance_docs_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."ACTIVE_COMPLIANCE_DOCS_STATUS" ;;
  }

  dimension: active_employment_info_update_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."ACTIVE_EMPLOYMENT_INFO_UPDATE_STATUS" ;;
  }

  dimension: active_payroll_info_update_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."ACTIVE_PAYROLL_INFO_UPDATE_STATUS" ;;
  }

  dimension: active_missing_onboarding_data_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."ACTIVE_MISSING_ONBOARDING_DATA_STATUS" ;;
  }

  dimension: onboarding_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."ONBOARDING_ID" ;;
  }

  dimension: number_of_employee_agreements_sent {
    type: number
    sql: ${TABLE}."NUMBER_OF_EMPLOYEE_AGREEMENTS_SENT" ;;
  }

  dimension: number_of_total_rejections {
    type: number
    sql: ${TABLE}."NUMBER_OF_TOTAL_REJECTIONS" ;;
  }

  dimension: number_of_additional_details_rejections {
    type: number
    sql: ${TABLE}."NUMBER_OF_ADDITIONAL_DETAILS_REJECTIONS" ;;
  }

  dimension: number_of_compliance_docs_rejections {
    type: number
    sql: ${TABLE}."NUMBER_OF_COMPLIANCE_DOCS_REJECTIONS" ;;
  }

  dimension: number_of_work_eligibility_rejections {
    type: number
    sql: ${TABLE}."NUMBER_OF_WORK_ELIGIBILITY_REJECTIONS" ;;
  }

  dimension: number_of_payroll_details_rejections {
    type: number
    sql: ${TABLE}."NUMBER_OF_PAYROLL_DETAILS_REJECTIONS" ;;
  }

  dimension: has_more_than_one_employee_agreement_sent {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."HAS_MORE_THAN_ONE_EMPLOYEE_AGREEMENT_SENT" ;;
  }

  dimension: is_ea_signed_by_employee {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."IS_EA_SIGNED_BY_EMPLOYEE" ;;
  }

  dimension: onboarding_checklist_items_done {
    type: string
    sql: ${TABLE}."ONBOARDING_CHECKLIST_ITEMS_DONE" ;;
  }

  dimension: invited_employee_email {
    type: string
    sql: ${TABLE}."INVITED_EMPLOYEE_EMAIL" ;;
  }

  dimension: last_onboarding_actioner {
    type: string
    sql: ${TABLE}."LAST_ACTIONER_EMAIL" ;;
  }

  dimension: onboarding_payroll_and_compliance_details_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."ONBOARDING_PAYROLL_AND_COMPLIANCE_DETAILS_STATUS" ;;
  }

  dimension: onboarding_work_eligibility_status {
    type: string
    group_label: "Current statuses"
    sql: ${TABLE}."ONBOARDING_WORK_ELIGIBILITY_STATUS" ;;
  }

  dimension_group: updated {
    type: time
    group_label: "Timestamps"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: cancelled {
    type: time
    group_label: "Timestamps"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: case when ${TABLE}."CURRENT_STEP" = 'Cancelled' then CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) end;;
  }

  dimension: work_eligibility_data_issue_url {
    type: string
    group_label: "Work eligibility onhold details"
    sql: ${TABLE}."WORK_ELIGIBILITY_DATA_ISSUE_URL" ;;
  }

  dimension: work_eligibility_data_issue_key {
    type: string
    group_label: "Work eligibility onhold details"
    sql: ${TABLE}."WORK_ELIGIBILITY_DATA_ISSUE_KEY" ;;
  }

  dimension: work_eligibility_data_onhold_description {
    type: string
    group_label: "Work eligibility onhold details"
    sql: ${TABLE}."WORK_ELIGIBILITY_DATA_ONHOLD_DESCRIPTION" ;;
  }

  dimension: work_eligibility_data_onhold_eta_resume_date {
    type: date
    group_label: "Work eligibility onhold details"
    sql: to_date(${TABLE}."WORK_ELIGIBILITY_DATA_ONHOLD_ETA_RESUME_DATE", 'YYYY/MM/DD') ;;
  }

  dimension: work_eligibility_data_onhold_reason {
    type: string
    group_label: "Work eligibility onhold details"
    sql: ${TABLE}."WORK_ELIGIBILITY_DATA_ONHOLD_REASON" ;;
  }

  dimension: ea_signing_paused_reason {
    type: string
    group_label: "EA signing paused details"
    sql: ${TABLE}."EA_SIGNING_PAUSED_REASON" ;;
  }

  dimension: ea_signing_paused_estimated_resume_date {
    type: date
    group_label: "EA signing paused details"
    sql: ${TABLE}."EA_SIGNING_PAUSED_ESTIMATED_RESUME_DATE" ;;
  }

  dimension: cancellation_actioner_email {
    type: string
    sql: ${TABLE}."CANCELLATION_ACTIONER_EMAIL" ;;
  }

  dimension: cancellation_actioner_type {
    type: string
    sql: ${TABLE}."CANCELLATION_ACTIONER_TYPE" ;;
  }


#####################################
#    ONBOARDING STEPS - TIMESTAMPS  #
#####################################

  dimension_group: all_docs_approved_waiting_for_ea_countersign_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."ALL_DOCS_APPROVED_WAITING_FOR_EA_COUNTERSIGN_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deposit_marked_as_paid_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."DEPOSIT_MARKED_AS_PAID_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_clicked_activation_link_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_CLICKED_ACTIVATION_LINK_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_onboarded_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_ONBOARDED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_provided_additional_info_timestamp_first_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_PROVIDED_ADDITIONAL_INFO_TIMESTAMP_FIRST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_provided_additional_info_timestamp_last_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_PROVIDED_ADDITIONAL_INFO_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_provided_bank_details_timestamp_first_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_PROVIDED_BANK_DETAILS_TIMESTAMP_FIRST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_provided_bank_details_timestamp_last_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_PROVIDED_BANK_DETAILS_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_provided_compliance_docs_timestamp_first_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_TIMESTAMP_FIRST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_provided_compliance_docs_timestamp_last_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_provided_payroll_compliance_details_timestamp_first_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_PROVIDED_PAYROLL_COMPLIANCE_DETAILS_TIMESTAMP_FIRST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_provided_payroll_compliance_details_timestamp_last_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_PROVIDED_PAYROLL_COMPLIANCE_DETAILS_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_provided_work_eligibility_details_timestamp_first_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_PROVIDED_WORK_ELIGIBILITY_DETAILS_TIMESTAMP_FIRST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_provided_work_eligibility_details_timestamp_last_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_PROVIDED_WORK_ELIGIBILITY_DETAILS_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: employee_signed_ea_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EMPLOYEE_SIGNED_EA_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ex_approved_additonal_info_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EX_APPROVED_ADDITONAL_INFO_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ex_approved_payroll_compliance_details_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EX_APPROVED_PAYROLL_COMPLIANCE_DETAILS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ex_approved_work_eligibility_details_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EX_APPROVED_WORK_ELIGIBILITY_DETAILS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ex_approved_compliance_docs_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EX_APPROVED_COMPLIANCE_DOCS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ex_rejected_additonal_info_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EX_REJECTED_ADDITONAL_INFO_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ex_rejected_payroll_compliance_details_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EX_REJECTED_PAYROLL_COMPLIANCE_DETAILS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ex_rejected_compliance_docs_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EX_REJECTED_COMPLIANCE_DOCS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ex_rejected_work_eligibility_details_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EX_REJECTED_WORK_ELIGIBILITY_DETAILS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: active_employee_provided_compliance_docs_timestamp_last_attempt {
    type: time
    group_label: "Timestamps post-active"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."ACTIVE_EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: active_employee_updated_employment_info_timestamp_last_attempt {
    type: time
    group_label: "Timestamps post-active"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."ACTIVE_EMPLOYEE_UPDATED_EMPLOYMENT_INFO_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: active_employee_updated_payroll_info_timestamp_last_attempt {
    type: time
    group_label: "Timestamps post-active"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."ACTIVE_EMPLOYEE_UPDATED_PAYROLL_INFO_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: active_employee_provided_mising_data_timestamp_last_attempt {
    type: time
    group_label: "Timestamps post-active"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."ACTIVE_EMPLOYEE_PROVIDED_MISING_DATA_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: active_ex_approved_compliance_docs_timestamp_last_attempt {
    type: time
    group_label: "Timestamps post-active"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."ACTIVE_EX_APPROVED_COMPLIANCE_DOCS_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: active_ex_approved_employment_info_timestamp_last_attempt {
    type: time
    group_label: "Timestamps post-active"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."ACTIVE_EX_APPROVED_EMPLOYMENT_INFO_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: active_ex_approved_payroll_info_timestamp_last_attempt {
    type: time
    group_label: "Timestamps post-active"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."ACTIVE_EX_APPROVED_PAYROLL_INFO_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: active_ex_approved_mising_data_timestamp_last_attempt {
    type: time
    group_label: "Timestamps post-active"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."ACTIVE_EX_APPROVED_MISING_DATA_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ex_sent_ea_timestamp_first_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."EX_SENT_EA_TIMESTAMP_FIRST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ex_sent_ea_timestamp_last_attempt {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date
    ]
    sql: CAST(${TABLE}."EX_SENT_EA_TIMESTAMP_LAST_ATTEMPT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_countersigned_ea_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."DEEL_COUNTERSIGNED_EA_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: work_eligibility_put_onhold_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."WORK_ELIGIBILITY_PUT_ONHOLD_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ea_signing_paused_timestamp {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."EA_SIGNING_PAUSED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  # FUNNEL DURATION

  dimension: onboarding_duration_days {
    group_label: "Funnel Duration"
    type: number
    label: "Onboarding duration [days]"
    sql: ${TABLE}."ONBOARDING_DURATION_DAYS" ;;
    value_format_name: duration_days
    description: "Duration of employee onboarding in days. Calculated as a difference between SOW signed date and EA countersigned by Deel. Only for completed onboardings."
  }

  dimension: onboarding_duration_business_days {
    group_label: "Funnel Duration"
    type: number
    label: "Onboarding duration [business days]"
    sql: ${TABLE}."ONBOARDING_DURATION_BUSINESS_DAYS" ;;
    value_format_name: duration_days
    description: "Duration of employee onboarding in business days days (excluding weekends). Calculated as a difference between SOW signed date and EA countersigned by Deel. Only for completed onboardings."
  }

  dimension_group: duration_addition_details_approved_to_ea_sent {
    group_label: "Funnel Duration"
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${ex_approved_additonal_info_timestamp_time} ;;
    sql_end: ${ex_sent_ea_timestamp_first_attempt_time} ;;
    description: "Time between HRX approving the employees additional details and sending the EA to the employee"
  }

  # Filter by status

  dimension: has_additional_info_provided {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."HAS_ADDITIONAL_INFO_PROVIDED" ;;
  }

  dimension: has_compliance_docs_provided {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."HAS_COMPLIANCE_DOCS_PROVIDED" ;;
  }

  dimension: has_payroll_and_compliance_details_provided {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."HAS_PAYROLL_AND_COMPLIANCE_DETAILS_PROVIDED" ;;
  }

  dimension: has_work_eligibility_provided {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}."HAS_WORK_ELIGIBILITY_PROVIDED" ;;
  }

  dimension: is_ea_countersigned {
    type: yesno
    group_label: "Flags"
    label: "Is EA countersigned?"
    sql: ${TABLE}."IS_EA_COUNTERSIGNED" ;;
  }

  # How much time onboarding waits on current status?

  # Actionable by Deel

  # ONBOARDING TASKS
  # HRX to review additional info
  dimension: duration_hours_since_employee_provided_additional_info_last_attempt {
    type: number
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_ADDITIONAL_INFO_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  dimension: duration_business_hours_since_employee_provided_additional_info_last_attempt {
    type: number
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_PROVIDED_ADDITIONAL_INFO_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  # HRX to review compliance documents
  dimension: duration_hours_since_employee_provided_compliance_docs_last_attempt {
    type: number
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  dimension: duration_business_hours_since_employee_provided_compliance_docs_last_attempt {
    type: number
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  # HRX to review payroll & compliance details
  dimension: duration_hours_since_employee_provided_payroll_compliance_details_last_attempt {
    type: number
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_PAYROLL_COMPLIANCE_DETAILS_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  dimension: duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt {
    type: number
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_PROVIDED_PAYROLL_COMPLIANCE_DETAILS_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  # HRX to review work eligibility
  dimension: duration_hours_since_employee_provided_work_eligibility_details_last_attempt {
    type: number
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_WORK_ELIGIBILITY_DETAILS_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  dimension: duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt {
    type: number
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_PROVIDED_WORK_ELIGIBILITY_DETAILS_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  # HRX to send employee agreement
  dimension: duration_hours_since_awaiting_to_send_employee_agreement_last_attempt {
    type: number
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."DURATION_HOURS_SINCE_AWAITING_TO_SEND_EMPLOYEE_AGREEMENT_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  dimension: duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt {
    type: number
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."DURATION_BUSINESS_HOURS_SINCE_AWAITING_TO_SEND_EMPLOYEE_AGREEMENT_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  # Oldest task actionable by HRX
  dimension: duration_business_hours_since_oldest_event_actionable_by_deel {
    type: number
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."DURATION_BUSINESS_HOURS_SINCE_OLDEST_EVENT_ACTIONABLE_BY_DEEL" ;;
    value_format_name: duration_hours
  }



  # POST-ACTIVE TASKS

  # Active contract - HRX to review compliance_docs
  dimension: active_duration_hours_since_employee_provided_compliance_docs_last_attempt {
    type: number
    group_label: "Post-active - Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."ACTIVE_DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  dimension: active_duration_business_hours_since_employee_provided_compliance_docs_last_attempt {
    type: number
    group_label: "Post-active - Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."ACTIVE_DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_PROVIDED_COMPLIANCE_DOCS_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  # Active contract - HRX to review employment info
  dimension: active_duration_hours_since_employee_updated_employment_info_last_attempt {
    type: number
    group_label: "Post-active - Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."ACTIVE_DURATION_HOURS_SINCE_EMPLOYEE_UPDATED_EMPLOYMENT_INFO_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  dimension: active_duration_business_hours_since_employee_updated_employment_info_last_attempt {
    type: number
    group_label: "Post-active - Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."ACTIVE_DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_UPDATED_EMPLOYMENT_INFO_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  # Active contract - HRX to review payroll info
  dimension: active_duration_hours_since_employee_updated_payroll_info_last_attempt {
    type: number
    group_label: "Post-active - Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."ACTIVE_DURATION_HOURS_SINCE_EMPLOYEE_UPDATED_PAYROLL_INFO_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  dimension: active_duration_business_hours_since_employee_updated_payroll_info_last_attempt {
    type: number
    group_label: "Post-active - Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."ACTIVE_DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_UPDATED_PAYROLL_INFO_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  # Active contract - HRX to review missing data
  dimension: active_duration_hours_since_employee_provided_mising_data_last_attempt {
    type: number
    group_label: "Post-active - Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."ACTIVE_DURATION_HOURS_SINCE_EMPLOYEE_PROVIDED_MISING_DATA_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  dimension: active_duration_business_hours_since_employee_provided_mising_data_last_attempt {
    type: number
    group_label: "Post-active - Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."ACTIVE_DURATION_BUSINESS_HOURS_SINCE_EMPLOYEE_PROVIDED_MISING_DATA_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  # Active contract - HRX oldest actionable duration
  dimension: active_duration_hours_since_oldest_event_actionable_by_deel {
    type: number
    group_label: "Post-active - Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."ACTIVE_DURATION_HOURS_SINCE_OLDEST_EVENT_ACTIONABLE_BY_DEEL" ;;
    value_format_name: duration_hours
  }

  dimension: active_duration_business_hours_since_oldest_event_actionable_by_deel {
    type: number
    group_label: "Post-active - Duration since last employee action - actionable by Deel"
    sql: ${TABLE}."ACTIVE_DURATION_BUSINESS_HOURS_SINCE_OLDEST_EVENT_ACTIONABLE_BY_DEEL" ;;
    value_format_name: duration_hours
  }


  #Actionable by employee

  dimension: duration_hours_since_welcome_email_sent {
    type: number
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${TABLE}."DURATION_HOURS_SINCE_WELCOME_EMAIL_SENT" ;;
    value_format_name: duration_hours
  }

  dimension: duration_hours_since_ex_sent_ea_last_attempt {
    type: number
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${TABLE}."DURATION_HOURS_SINCE_EX_SENT_EA_LAST_ATTEMPT" ;;
    value_format_name: duration_hours
  }

  dimension: duration_hours_since_awaiting_additional_info_submit {
    type: number
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${TABLE}."DURATION_HOURS_SINCE_AWAITING_ADDITIONAL_INFO_SUBMIT" ;;
    value_format_name: duration_hours
  }

  dimension: duration_hours_since_awaiting_compliance_docs_submit {
    type: number
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${TABLE}."DURATION_HOURS_SINCE_AWAITING_COMPLIANCE_DOCS_SUBMIT" ;;
    value_format_name: duration_hours
  }

  dimension: duration_hours_since_awaiting_payroll_and_compliance_details_submit {
    type: number
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${TABLE}."DURATION_HOURS_SINCE_AWAITING_PAYROLL_AND_COMPLIANCE_DETAILS_SUBMIT" ;;
    value_format_name: duration_hours
  }

  dimension: duration_hours_since_awaiting_work_eligibility_submit {
    type: number
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${TABLE}."DURATION_HOURS_SINCE_AWAITING_WORK_ELIGIBILITY_SUBMIT" ;;
    value_format_name: duration_hours
  }

  dimension: duration_hours_since_additional_info_rejected {
    type: number
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${TABLE}."DURATION_HOURS_SINCE_ADDITIONAL_INFO_REJECTED" ;;
    value_format_name: duration_hours
  }

  dimension: duration_hours_since_compliance_docs_rejected {
    type: number
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${TABLE}."DURATION_HOURS_SINCE_COMPLIANCE_DOCS_REJECTED" ;;
    value_format_name: duration_hours
  }

  dimension: duration_hours_since_payroll_and_compliance_details_rejected {
    type: number
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${TABLE}."DURATION_HOURS_SINCE_PAYROLL_AND_COMPLIANCE_DETAILS_REJECTED" ;;
    value_format_name: duration_hours
  }

  dimension: duration_hours_since_work_eligibility_rejected {
    type: number
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${TABLE}."DURATION_HOURS_SINCE_WORK_ELIGIBILITY_REJECTED" ;;
    value_format_name: duration_hours
  }

  #Onhold or paused

  dimension: duration_hours_since_work_eligibility_put_onhold {
    type: number
    group_label: "Work eligibility onhold details"
    sql: ${TABLE}."DURATION_HOURS_SINCE_WORK_ELIGIBILITY_PUT_ONHOLD" ;;
    value_format_name: duration_hours
  }

  dimension: duration_hours_since_ea_signing_paused {
    type: number
    group_label: "EA signing paused details"
    sql: ${TABLE}."DURATION_HOURS_SINCE_EA_SIGNING_PAUSED" ;;
    value_format_name: duration_hours
  }

  # Dimensions for HRX Daily Tasks dashboard

  dimension: is_aged_or_expired {
    type: yesno
    group_label: "HRX - daily tasks dimensions"
    sql: ${TABLE}."IS_AGED_OR_EXPIRED" ;;
  }

  dimension: aged_or_expired_category {
    type: string
    group_label: "HRX - daily tasks dimensions"
    sql: ${TABLE}."AGED_OR_EXPIRED_CATEGORY";;
  }

  dimension: is_actionable_by_deel {
    type: yesno
    group_label: "HRX - daily tasks dimensions"
    sql: ${TABLE}."IS_ACTIONABLE_BY_DEEL" ;;
  }

  dimension: is_active_actionable_by_deel {
    type: yesno
    group_label: "HRX - daily tasks dimensions"
    sql: ${TABLE}."IS_ACTIVE_ACTIONABLE_BY_DEEL" ;;
  }

  dimension: post_active_tasks {
    type: string
    group_label: "HRX - daily tasks dimensions"
    sql: ${TABLE}."POST_ACTIVE_TASKS" ;;
  }

  dimension: duration_hours_since_last_onboarding_update {
    type: number
    group_label: "HRX - daily tasks dimensions"
    sql: ${TABLE}."DURATION_HOURS_SINCE_LAST_ONBOARDING_UPDATE" ;;
    value_format_name: duration_hours
  }

  dimension: duration_business_hours_since_last_onboarding_update {
    type: number
    group_label: "HRX - daily tasks dimensions"
    sql: ${TABLE}."DURATION_BUSINESS_HOURS_SINCE_LAST_ONBOARDING_UPDATE" ;;
    value_format_name: duration_hours
  }


#########################
#   CUSTOM DIMENSIONS   #
#########################

  dimension: duration_hour_additional_info_submitted_to_approved {
    type: number
    sql: datediff(minute, ${employee_provided_additional_info_timestamp_first_attempt_time}, ${ex_approved_additonal_info_timestamp_time}) / 60 ;;
    value_format_name: duration_hours
  }

  dimension: is_duration_above_x_days {
    type: yesno
    hidden: yes
    sql: case when ${onboarding_duration_days} > (coalesce(${eor_country_data.start_date_buffer}, 9) + 1) then true else false end;; #take start date buffer but if it is null, then take 9 days
  }

  dimension: dynamic_timeframe_deel_countersigned_ea {
    type: string
    group_label: "Dynamic timeframes"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${deel_countersigned_ea_timestamp_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${deel_countersigned_ea_timestamp_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${deel_countersigned_ea_timestamp_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${deel_countersigned_ea_timestamp_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_created {
    type: string
    group_label: "Dynamic timeframes"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_updated {
    type: string
    group_label: "Dynamic timeframes"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${updated_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${updated_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${updated_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${updated_quarter})
    END ;;
  }


################
#    MEASURES  #
################

  measure: count {
    type: count
    drill_fields: [detail*]
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ since_oldest_event_actionable_by_deel_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_oldest_event_actionable_by_deel+desc"}
    link: {label: "Deel actionable - review additional info - detailed list"  url: "{{ since_employee_provided_additional_info_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_additional_info_last_attempt+desc"}
    link: {label: "Deel actionable - review compliance docs - detailed list"  url: "{{ since_employee_provided_compliance_docs_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_compliance_docs_last_attempt+desc"}
    link: {label: "Deel actionable - review payroll & compliance - detailed list"  url: "{{ since_employee_provided_payroll_compliance_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt+desc"}
    link: {label: "Deel actionable - review work eligibility - detailed list"  url: "{{ since_employee_provided_work_eligibility_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt+desc"}
    link: {label: "Deel actionable - send EA - detailed list"  url: "{{ since_awaiting_to_send_employee_agreement_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt+desc"}
    link: {label: "On-hold - work eligibility - detailed list"  url: "{{ since_since_work_eligibility_put_onhold_details._link }}&sorts=eor_employee_onboarding_flows.work_eligibility_data_onhold_eta_resume_date+asc"}
    link: {label: "Paused - EA signing - detailed list"  url: "{{ since_ea_signing_paused_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_ea_signing_paused+desc"}
  }

  measure: count_countersigned {
    type: count
    filters: [is_ea_countersigned: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_post_active_actionable {
    type: count
    filters: [is_active_actionable_by_deel: "Yes"]
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ active_since_oldest_event_actionable_by_deel_details._link }}&sorts=eor_employee_onboarding_flows.active_duration_business_hours_since_oldest_event_actionable_by_deel+desc"}
  }

  measure: count_onboardings_above_x_days {
    type: count
    label: "Count onboardings completed exceeding 10d"
    filters: [is_duration_above_x_days: "Yes", is_ea_countersigned: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_onboardings_with_delayed_start_date {
    type: count
    label: "Count onboardings with delayed start date"
    filters: [eor_sow.is_start_date_delayed_without_amendment: "Yes", is_ea_countersigned: "Yes"]
    drill_fields: [detail*]
  }

  measure: median_onboaring_duration_days {
    type: number
    label: "Median onboarding duration [days]."
    group_label: "Processing times"
    sql: median(${onboarding_duration_days}) ;;
    value_format_name: duration_days
    drill_fields: [detail*]
    description: "Median duration of employee onboarding in days. Calculated as a difference between SOW signed date and EA countersigned by Deel. Only for completed onboardings."
  }

  measure: avg_onboaring_duration_days {
    type: average
    label: "AVG onboarding duration [days]."
    group_label: "Processing times"
    sql: ${onboarding_duration_days} ;;
    value_format_name: duration_days
    drill_fields: [detail*]
    description: "AVG duration of employee onboarding in days. Calculated as a difference between SOW signed date and EA countersigned by Deel. Only for completed onboardings."
  }

  measure: pct_onboaring_duration_above_x_days {
    type: number
    label: "% onboarded in above 10 days"
    sql: ${count_onboardings_above_x_days} / nullif(${count_countersigned}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percantage of onboardings with countersigned EA that were processed above stard date buffer + 1 days in total."
  }

  measure: pct_onboaring_with_delayed_start_date {
    type: number
    label: "% onboarded with delayed start date"
    sql: ${count_onboardings_with_delayed_start_date} / nullif(${count_countersigned}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percantage of onboardings with delayed start date that wasn't requested by a client via amnedment."
  }


  # How much time onboarding waits on current status?

  # Actionable by Deel


  measure: avg_hours_since_employee_provided_additional_info_last_attempt {
    type: average
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${duration_hours_since_employee_provided_additional_info_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between employee provided additional info and current timestamp."
    link: {label: "Deel actionable - review additional info - detailed list"  url: "{{ since_employee_provided_additional_info_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_additional_info_last_attempt+desc"}
  }

  measure: avg_hours_since_employee_provided_employee_provided_compliance_docs_last_attempt {
    type: average
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${duration_hours_since_employee_provided_compliance_docs_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between employee provided compliance docs and current timestamp."
    link: {label: "Deel actionable - review compliance docs - detailed list"  url: "{{ since_employee_provided_compliance_docs_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_compliance_docs_last_attempt+desc"}
  }

  measure: avg_hours_since_employee_provided_employee_provided_payroll_compliance_details_last_attempt {
    type: average
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${duration_hours_since_employee_provided_payroll_compliance_details_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between employee provided payroll compliance details and current timestamp."
    link: {label: "Deel actionable - review payroll & compliance - detailed list"  url: "{{ since_employee_provided_payroll_compliance_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_payroll_compliance_details_last_attempt+desc"}
  }

  measure: avg_hours_since_employee_provided_employee_provided_work_eligibility_details_last_attempt {
    type: average
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${duration_hours_since_employee_provided_work_eligibility_details_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between employee provided work eligibility details and current timestamp."
    link: {label: "Deel actionable - review work eligibility - detailed list"  url: "{{ since_employee_provided_work_eligibility_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_work_eligibility_details_last_attempt+desc"}
  }

  measure: avg_hours_since_awaiting_to_send_employee_agreement_last_attempt {
    type: average
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${duration_hours_since_awaiting_to_send_employee_agreement_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between EA is ready to be sent and current timestamp."
    link: {label: "Deel actionable - send EA - detailed list"  url: "{{ since_awaiting_to_send_employee_agreement_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_awaiting_to_send_employee_agreement_last_attempt+desc"}
  }

  measure: avg_business_hours_since_employee_provided_additional_info_last_attempt {
    type: average
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${duration_business_hours_since_employee_provided_additional_info_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in business hours (excluding weekends) between employee provided additional info and current timestamp."
    link: {label: "Deel actionable - review additional info - detailed list"  url: "{{ since_employee_provided_additional_info_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_additional_info_last_attempt+desc"}
  }

  measure: avg_business_hours_since_employee_provided_employee_provided_compliance_docs_last_attempt {
    type: average
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${duration_business_hours_since_employee_provided_compliance_docs_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends)  between employee provided compliance docs and current timestamp."
    link: {label: "Deel actionable - review compliance docs - detailed list"  url: "{{ since_employee_provided_compliance_docs_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_compliance_docs_last_attempt+desc"}
  }

  measure: avg_business_hours_since_employee_provided_employee_provided_payroll_compliance_details_last_attempt {
    type: average
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends)  between employee provided payroll compliance details and current timestamp."
    link: {label: "Deel actionable - review payroll & compliance - detailed list"  url: "{{ since_employee_provided_payroll_compliance_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_payroll_compliance_details_last_attempt+desc"}
  }

  measure: avg_business_hours_since_employee_provided_employee_provided_work_eligibility_details_last_attempt {
    type: average
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends)  between employee provided work eligibility details and current timestamp."
    link: {label: "Deel actionable - review work eligibility - detailed list"  url: "{{ since_employee_provided_work_eligibility_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_work_eligibility_details_last_attempt+desc"}
  }

  measure: avg_business_hours_since_awaiting_to_send_employee_agreement_last_attempt {
    type: average
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends)  between EA is ready to be sent and current timestamp."
    link: {label: "Deel actionable - send EA - detailed list"  url: "{{ since_awaiting_to_send_employee_agreement_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_awaiting_to_send_employee_agreement_last_attempt+desc"}
  }

  measure: avg_business_hours_since_since_oldest_event_actionable_by_deel {
    type: average
    group_label: "Duration since last employee action - actionable by Deel"
    sql: ${duration_business_hours_since_oldest_event_actionable_by_deel}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends)  since oldest event actionable by Deel."
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ since_oldest_event_actionable_by_deel_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_oldest_event_actionable_by_deel+desc"}
  }

  measure: avg_active_business_hours_since_since_oldest_event_actionable_by_deel {
    type: average
    group_label: "Post-active - Duration since last employee action - actionable by Deel"
    sql: ${active_duration_business_hours_since_oldest_event_actionable_by_deel}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends) since oldest event actionable by Deel - for post active tasks."
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ active_since_oldest_event_actionable_by_deel_details._link }}&sorts=eor_employee_onboarding_flows.active_duration_business_hours_since_oldest_event_actionable_by_deel+desc"}
  }

  # Actionable by Deel - Count SLA at risk

  measure: count_sla_at_risk_duration_hours_since_employee_provided_additional_info {
    type: count
    group_label: "SLA as risk"
    filters: [duration_business_hours_since_employee_provided_additional_info_last_attempt: ">=16 and <24"]
    link: {label: "Deel actionable - review additional info - detailed list"  url: "{{ since_employee_provided_additional_info_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_additional_info_last_attempt+desc"}
  }

  measure: count_sla_at_risk_duration_hours_since_employee_provided_compliance_docs {
    type: count
    group_label: "SLA as risk"
    filters: [duration_business_hours_since_employee_provided_compliance_docs_last_attempt: ">=16 and <24"]
    link: {label: "Deel actionable - review compliance docs - detailed list"  url: "{{ since_employee_provided_compliance_docs_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_compliance_docs_last_attempt+desc"}
  }

  measure: count_sla_at_risk_duration_hours_since_employee_provided_payroll_compliance_details {
    type: count
    group_label: "SLA as risk"
    filters: [duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt: ">=16 and <24"]
    link: {label: "Deel actionable - review payroll & compliance - detailed list"  url: "{{ since_employee_provided_payroll_compliance_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt+desc"}
  }

  measure: count_sla_at_risk_duration_hours_since_employee_provided_work_eligibility_details {
    type: count
    group_label: "SLA as risk"
    filters: [duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt: ">=16 and <24"]
    link: {label: "Deel actionable - review work eligibility - detailed list"  url: "{{ since_employee_provided_work_eligibility_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt+desc"}
  }

  measure: count_sla_at_risk_duration_hours_since_awaiting_to_send_employee_agreement {
    type: count
    group_label: "SLA as risk"
    filters: [duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt: ">=16 and <24"]
    link: {label: "Deel actionable - send EA - detailed list"  url: "{{ since_awaiting_to_send_employee_agreement_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt+desc"}
  }


  # Actionable by Deel -Count SLAs missed

  measure: count_sla_missed_duration_hours_since_employee_provided_additional_info {
    type: count
    group_label: "SLA missed"
    filters: [duration_business_hours_since_employee_provided_additional_info_last_attempt: ">=24"]
    link: {label: "Deel actionable - review additional info - detailed list"  url: "{{ since_employee_provided_additional_info_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_additional_info_last_attempt+desc"}
  }

  measure: count_sla_missed_duration_hours_since_employee_provided_compliance_docs {
    type: count
    group_label: "SLA missed"
    filters: [duration_business_hours_since_employee_provided_compliance_docs_last_attempt: ">=24"]
    link: {label: "Deel actionable - review compliance docs - detailed list"  url: "{{ since_employee_provided_compliance_docs_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_compliance_docs_last_attempt+desc"}
  }

  measure: count_sla_missed_duration_hours_since_employee_provided_payroll_compliance_details {
    type: count
    group_label: "SLA missed"
    filters: [duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt: ">=24"]
    link: {label: "Deel actionable - review payroll & compliance - detailed list"  url: "{{ since_employee_provided_payroll_compliance_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt+desc"}
  }

  measure: count_sla_missed_duration_hours_since_employee_provided_work_eligibility_details {
    type: count
    group_label: "SLA missed"
    filters: [duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt: ">=24"]
    link: {label: "Deel actionable - review work eligibility - detailed list"  url: "{{ since_employee_provided_work_eligibility_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt+desc"}
  }

  measure: count_sla_missed_duration_hours_since_awaiting_to_send_employee_agreement {
    type: count
    group_label: "SLA missed"
    filters: [duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt: ">=24"]
    link: {label: "Deel actionable - send EA - detailed list"  url: "{{ since_awaiting_to_send_employee_agreement_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt+desc"}
  }


  #Actionable by employee

  measure: avg_hours_since_welcome_email_sent {
    type: average
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${duration_hours_since_welcome_email_sent}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, duration_hours_since_welcome_email_sent]
    description: "AVG duration in hours between welcome email sent and current timestamp."
  }

  measure: avg_hours_since_ex_sent_ea_last_attempt {
    type: average
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${duration_hours_since_ex_sent_ea_last_attempt}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, duration_hours_since_ex_sent_ea_last_attempt]
    description: "AVG duration in hours between EA sent and current timestamp."
  }

  measure: avg_hours_since_awaiting_additional_info_submit {
    type: average
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${duration_hours_since_awaiting_additional_info_submit}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, duration_hours_since_awaiting_additional_info_submit]
    description: "AVG duration in hours between awaiting additional info submit and current timestamp."
  }

  measure: avg_hours_since_awaiting_compliance_docs_submit {
    type: average
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${duration_hours_since_awaiting_compliance_docs_submit}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, duration_hours_since_awaiting_compliance_docs_submit]
    description: "AVG duration in hours between awaiting compliance docs submit and current timestamp."
  }

  measure: avg_hours_since_awaiting_payroll_and_compliance_details_submit{
    type: average
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${duration_hours_since_awaiting_payroll_and_compliance_details_submit}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, duration_hours_since_awaiting_payroll_and_compliance_details_submit]
    description: "AVG duration in hours between awaiting payroll compliance details submit and current timestamp."
  }

  measure: avg_hours_since_awaiting_work_eligibility_submit {
    type: average
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${duration_hours_since_awaiting_work_eligibility_submit}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, duration_hours_since_awaiting_work_eligibility_submit]
    description: "AVG duration in hours between awaiting work eligibility submit and current timestamp."
  }

  measure: avg_hours_since_additional_info_rejected {
    type: average
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${duration_hours_since_additional_info_rejected}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, duration_hours_since_additional_info_rejected]
    description: "AVG duration in hours between additional info rejected and current timestamp."
  }

  measure: avg_hours_since_compliance_docs_rejected {
    type: average
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${duration_hours_since_compliance_docs_rejected}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, duration_hours_since_compliance_docs_rejected]
    description: "AVG duration in hours between compliance docs rejected and current timestamp."
  }

  measure: avg_hours_since_payroll_and_compliance_details_rejected {
    type: average
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${duration_hours_since_payroll_and_compliance_details_rejected}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, duration_hours_since_payroll_and_compliance_details_rejected]
    description: "AVG duration in hours between payroll and compliance details rejected and current timestamp."
  }

  measure: avg_hours_since_work_eligibility_rejected {
    type: average
    group_label: "Duration since last Deel action - actionable by employee"
    sql: ${duration_hours_since_work_eligibility_rejected}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, duration_hours_since_work_eligibility_rejected]
    description: "AVG duration in hours between work eligibility rejected and current timestamp."
  }


  #Onhold or paused

  measure: avg_hours_since_hours_since_work_eligibility_put_onhold {
    type: average
    group_label: "Duration since last Deel action - onhold or paused"
    sql: ${duration_hours_since_work_eligibility_put_onhold}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between work eligibility put onhold and current timestamp."
    link: {label: "On-hold - work eligibility - detailed list"  url: "{{ since_since_work_eligibility_put_onhold_details._link }}&sorts=eor_employee_onboarding_flows.work_eligibility_data_onhold_eta_resume_date+asc"}
  }

  measure: avg_hours_since_ea_signing_paused {
    type: average
    group_label: "Duration since last Deel action - onhold or paused"
    sql: ${duration_hours_since_ea_signing_paused}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between EA signing paused and current timestamp."
    link: {label: "Paused - EA signing - detailed list"  url: "{{ since_ea_signing_paused_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_ea_signing_paused+desc"}
  }

  # Funnel Measures

  measure: median_minutes_additional_details_approved_to_ea_sent {
    group_label: "Funnel Duration"
    type: median
    sql: ${minutes_duration_addition_details_approved_to_ea_sent} ;;
    description: "Median time in minutes from additional details approved to EA sent"
  }

  measure: median_hours_additional_details_approved_to_ea_sent {
    group_label: "Funnel Duration"
    type: median
    sql: ${hours_duration_addition_details_approved_to_ea_sent} ;;
    description: "Median time in hours from additional details approved to EA sent"
  }

  measure: av_hours_additional_details_approved_to_ea_sent {
    group_label: "Funnel Duration"
    type: average
    sql: ${hours_duration_addition_details_approved_to_ea_sent} ;;
    description: "Average time in hours from additional details approved to EA sent"
  }

  # Rejections
  measure: avg_number_of_total_rejections {
    group_label: "Rejections stats"
    type: average
    sql: ${number_of_total_rejections} ;;
    description: "Average number of rejections on additional details, payroll details, compliance docs and work eligibility details."
  }

  measure: avg_number_of_additional_details_rejections {
    group_label: "Rejections stats"
    type: average
    sql: ${number_of_additional_details_rejections} ;;
    description: "Average number of rejections of additional details."
  }

  measure: avg_number_of_compliance_docs_rejections {
    group_label: "Rejections stats"
    type: average
    sql: ${number_of_compliance_docs_rejections} ;;
    description: "Average number of rejections of compliance docs."
  }

  measure: avg_number_of_work_eligibility_rejections {
    group_label: "Rejections stats"
    type: average
    sql: ${number_of_work_eligibility_rejections} ;;
    description: "Average number of rejections of work eligibility details."
  }

  measure: avg_number_of_payroll_details_rejections {
    group_label: "Rejections stats"
    type: average
    sql: ${number_of_payroll_details_rejections} ;;
    description: "Average number of rejections of payroll details."
  }



##########################################################
#     DUMMY MEASURES - FOR DIFFERENT DRILL DOWN SETS     #
##########################################################

# Actionable by Deel

  measure: since_employee_provided_additional_info_details {
    drill_fields: [detail*, duration_business_hours_since_employee_provided_additional_info_last_attempt]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_employee_provided_compliance_docs_details {
    drill_fields: [detail*, duration_business_hours_since_employee_provided_compliance_docs_last_attempt]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_employee_provided_payroll_compliance_details {
    drill_fields: [detail*, duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_employee_provided_work_eligibility_details {
    drill_fields: [detail*, duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_awaiting_to_send_employee_agreement_details {
    drill_fields: [detail*, duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_oldest_event_actionable_by_deel_details {
    drill_fields: [detail*, last_onboarding_actioner, duration_hours_since_work_eligibility_put_onhold, duration_hours_since_ea_signing_paused, duration_hours_since_last_onboarding_update, aged_or_expired_category, duration_business_hours_since_oldest_event_actionable_by_deel]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_since_work_eligibility_put_onhold_details {
    drill_fields: [detail*, duration_hours_since_work_eligibility_put_onhold, work_eligibility_data_onhold_reason, work_eligibility_data_onhold_description, work_eligibility_data_onhold_eta_resume_date, work_eligibility_data_issue_url, work_eligibility_data_issue_key]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_ea_signing_paused_details {
    drill_fields: [detail*, duration_hours_since_ea_signing_paused, ea_signing_paused_reason]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: active_since_oldest_event_actionable_by_deel_details {
    drill_fields: [detail_active*]
    hidden:yes
    sql: 1=1 ;;
  }




################
#     SETS     #
################

  set: detail {
    fields: [
      contract.admin_dash_link,
      employee_manager_link,
      onboarding_id,
      country.country,
      eor_contracts_base.employee_legal_name,
      eor.eor_name,
      eor_contracts_base.start_date,
      eor_contracts_base.actual_start_date,
      organization.organization_id,
      organization.company_name,
      organization.csm_tier,
      organization.csm_email,
      organization.account_owner,
      organization.account_owner_email,
      eor_contracts_base.cancellation_reason,
      eor_contracts_base.cancellation_message,
      cancellation_actioner_type,
      cancellation_actioner_email,
      created_time,
      deel_countersigned_ea_timestamp_time,
      cancelled_time,
      onboarding_duration_days,
      current_step,
      is_completed,
      awaiting_countersign_affiliate_status,
      awaiting_countersign_bank_details_status,
      awaiting_countersign_deposit_status,
      onboarding_compliance_docs_status,
      onboarding_ea_additional_details_status,
      onboarding_work_eligibility_status,
      onboarding_payroll_and_compliance_details_status,
      onboarding_ea_signing_status,
      onboarding_ea_general_status
    ]
  }

  set: detail_active {
    fields: [
      contract.admin_dash_link,
      employee_manager_link,
      onboarding_id,
      country.country,
      eor_contracts_base.employee_legal_name,
      eor.eor_name,
      eor_contracts_base.actual_start_date,
      current_step,
      is_completed,
      active_compliance_docs_status,
      active_employment_info_update_status,
      active_payroll_info_update_status,
      active_missing_onboarding_data_status,
      active_duration_business_hours_since_oldest_event_actionable_by_deel
    ]
  }


################
#  PARAMETERS  #
################

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Month"
  }
}
