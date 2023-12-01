view: fact_gp_payroll_cycles {
  sql_table_name: "DBT_PAYROLL"."FACT_GP_PAYROLL_CYCLES"
    ;;

##################
#---VIEW ADMIN---#
##################

# Owner: Joao Ducatti
# Created date: 2023-05-11
# Updated date: 2023-10-04
# Description: This view contain data about GP payroll cycles. It should be used to understand the state of each payroll event inside each cycle

##################
#---PARAMETERS---#
##################

##################
#---DIMENSIONS---#
##################

  dimension: payroll_event_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }

  dimension: cycle_action_state {
    type: string
    sql: ${TABLE}."CYCLE_ACTION_STATE" ;;
    description: "Current status of the payroll cycle"
  }

  dimension_group: cycle_end {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    sql: ${TABLE}."CYCLE_END_DATE" ;;
  }

  dimension_group: cycle_lock {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CYCLE_LOCK_AT" AS TIMESTAMP_NTZ) ;;
    description: "Suggested lock date for the payroll cycle"
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: datetime
    sql: ${TABLE}."CYCLE_START_DATE" ;;
  }

  dimension: cycle_state {
    type: string
    sql: ${TABLE}."CYCLE_STATE" ;;
    description: "State of the payroll cycle, can be OPEN, LOCKED, or CLOSED"
  }

  dimension: cycle_type {
    type: string
    sql: ${TABLE}."CYCLE_TYPE" ;;
    description: "Type of the payroll cycle, can be BIWEEKLY, MONTHLY, or BIMONTHLY"
  }

  dimension: payroll_approval_status {
    type: string
    sql: ${TABLE}."PAYROLL_APPROVAL_STATUS" ;;
    description: "The payroll approval status, comparing the first payroll approved date by client and the expected approval date. First payroll approved date is the first date the client approved the payroll event"
  }

  dimension: payroll_submission_status {
    type: string
    description: "The payroll submission status, comparing the first payroll submission date by client and the expected submission date. First payroll submission date is the first date the client submitted the payroll report"
    sql: ${TABLE}."PAYROLL_SUBMISSION_STATUS" ;;
  }

  dimension: payroll_publishing_status {
    type: string
    description: "The payroll publishing status, comparing the first payroll published date by PRM and the expected published date. First payroll published date is the first date the PRM published the payroll package on GP Cycle View"
    sql: ${TABLE}."PAYROLL_PUBLISHING_STATUS" ;;
  }

  dimension: payslip_publishing_status {
    type: string
    description: "The payslip publishing status, comparing the first payroll`s payslip published date and the expected payslip publishing date. Payslip published date is the date when a GPPayslip is published and this field consider the first payslip published date for each payroll "
    sql: ${TABLE}."PAYSLIP_PUBLISHING_STATUS" ;;
  }

  dimension: payroll_submission_datediff {
    type: number
    sql: ${TABLE}."PAYROLL_SUBMISSION_DATEDIFF" ;;
    description: "Date difference between expected_payroll_submission_date and first_payroll_submitted_at"
  }

  dimension: payroll_publishing_datediff {
    type: number
    sql: ${TABLE}."PAYROLL_PUBLISHING_DATEDIFF" ;;
    description: "Date difference between expected_payroll_publishing_date and first_payroll_published_at"
  }

  dimension: payroll_approval_datediff {
    type: number
    sql: ${TABLE}."PAYROLL_APPROVAL_DATEDIFF" ;;
    description: "Date difference between expected_payroll_approval_date and first_payroll_approved_at"
  }

  dimension: days_till_expected_payroll_submission {
    type: number
    sql: ${TABLE}."DAYS_TILL_EXPECTED_PAYROLL_SUBMISSION" ;;
  }

  dimension: days_till_expected_payroll_publishing {
    type: number
    sql: ${TABLE}."DAYS_TILL_EXPECTED_PAYROLL_PUBLISHING" ;;
  }

  dimension: days_till_expected_payroll_approval {
    type: number
    sql: ${TABLE}."DAYS_TILL_EXPECTED_PAYROLL_APPROVAL" ;;
  }

  dimension_group: expected_pay {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."EXPECTED_PAY_DATE" ;;
    description: "Pay Date in payroll calendar"
  }

  dimension_group: expected_payment_receipt {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."EXPECTED_PAYMENT_RECEIPT_DATE" ;;
    description: "Payment Receipt date in payroll calendar"
  }

  dimension_group: expected_payroll_approval {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."EXPECTED_PAYROLL_APPROVAL_DATE" ;;
    description: "Payroll Approval date in payroll calendar"
  }

  dimension_group: expected_payroll_funding {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."EXPECTED_PAYROLL_FUNDING_DATE" ;;
    description: "Payroll Funding date in payroll calendar"
  }

  dimension_group: expected_payroll_publishing {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."EXPECTED_PAYROLL_PUBLISHING_DATE" ;;
    description: "Payroll Publishing date in payroll calendar"
  }

  dimension_group: expected_payroll_submission {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."EXPECTED_PAYROLL_SUBMISSION_DATE" ;;
    description: "Payroll Submission date in payroll calendar"
  }

  dimension_group: expected_payslips_published {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."EXPECTED_PAYSLIPS_PUBLISHED_DATE" ;;
    description: "Payslips Published in payroll calendar"
  }

  dimension_group: first_payroll_approved {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_PAYROLL_APPROVED_AT" ;;
    description: "First time client approved the payroll package"
  }

  dimension_group: first_payroll_published {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_PAYROLL_PUBLISHED_AT" ;;
    description: "First time payroll was published by PRM"
  }

  dimension_group: first_payroll_submitted {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_PAYROLL_SUBMITTED_AT" ;;
    description: "First time client submitted the payroll report"
  }


  dimension_group: first_payslip_published {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_PAYSLIP_PUBLISHED_AT" ;;
    description: "After a payroll is closed, this is the first timestamp of when the payslip has been published on entity + cycle level"
  }

  dimension_group: payroll_event_created {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."PAYROLL_EVENT_CREATED_AT" ;;
    description: "The creation date of payroll event"
  }

  dimension_group: last_payslip_published_at {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_PAYSLIP_PUBLISHED_AT" ;;
    description: "After a payroll is closed, this is the last timestamp of when the payslip has been published on entity + cycle level"
  }

  dimension: icp_id {
    type: number
    sql: ${TABLE}."ICP_ID" ;;
  }

  dimension: is_payroll_entity_setting_active {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_SETTING_ACTIVE" ;;
  }

  dimension: payroll_event_type {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_TYPE" ;;
  }

  dimension: is_liability_payment_uploaded {
    type: yesno
    description: "TRUE value if a payroll event has generated Liability Payment package"
    sql: ${TABLE}."IS_LIABILITY_PAYMENT_UPLOADED" ;;
  }

  dimension: is_salary_payment_uploaded {
    type: yesno
    description: "TRUE value if a payroll event has generated Salary Payment package"
    sql: ${TABLE}."IS_SALARY_PAYMENT_UPLOADED" ;;
  }

  dimension: is_gl_report_uploaded {
    type: yesno
    description: "TRUE value if a payroll event has uploaded General Ledger report"
    sql: ${TABLE}."IS_GL_REPORT_UPLOADED" ;;
  }

  dimension: is_liabilities_report_uploaded {
    type: yesno
    description: "TRUE value if a payroll event has uploaded Liabilities report"
    sql: ${TABLE}."IS_LIABILITIES_REPORT_UPLOADAD" ;;
  }

  dimension: is_g2n_report_uploaded {
    type: yesno
    description: "TRUE value if a payroll event has uploaded G2N report"
    sql: ${TABLE}."IS_G2N_REPORT_UPLOADED" ;;
  }

  dimension: is_soft_gp_enabled {
    type: yesno
    description: "TRUE value if a entity payroll is processed by a third party"
    sql: ${TABLE}."IS_SOFT_GP_ENABLED" ;;
  }

  dimension_group: last_payroll_approved {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_PAYROLL_APPROVED_AT" ;;
    description: "Last time client approved the payroll package, null if only approved once"
  }

  dimension_group: last_payroll_published {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_PAYROLL_PUBLISHED_AT" ;;
    description: "Last time PRM published the payroll package, null if only published once"
  }

  dimension_group: last_payroll_submitted {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_PAYROLL_SUBMITTED_AT" ;;
    description: "Last time client submitted the payroll report, null if only submitted once"
  }

  dimension: payroll_calendar_id {
    type: string
    sql: ${TABLE}."PAYROLL_CALENDAR_ID" ;;
  }

  dimension: payroll_cycle_reference {
    type: string
    sql: ${TABLE}."PAYROLL_CYCLE_REFERENCE" ;;
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  dimension: payroll_schedule_id {
    type: string
    sql: ${TABLE}."PAYROLL_SCHEDULE_ID" ;;
  }

  dimension: payroll_settings_id {
    type: string
    sql: ${TABLE}."PAYROLL_SETTINGS_ID" ;;
  }

  dimension: hours_between_submitted_to_prm_uploaded {
    type: number
    group_label: "Time Difference Between Payroll Status"
    description: "Difference in hours between the date of the payroll report submitted by the client and the date the PRM uploaded the packages"
    sql: ${TABLE}."HOURS_BETWEEN_SUBMITTED_TO_PRM_UPLOADED" ;;
  }

  dimension: hours_between_prm_uploaded_to_published {
    type: number
    group_label: "Time Difference Between Payroll Status"
    description: "Difference in hours between the date the PRM uploaded the packages and the date the PRM published the packages"
    sql: ${TABLE}."HOURS_BETWEEN_PRM_UPLOADED_TO_PUBLISHED" ;;
  }

  dimension: hours_between_published_to_approved {
    type: number
    group_label: "Time Difference Between Payroll Status"
    description: "Difference in hours between the date the PRM published the packages and the date the client approved the payroll event"
    sql: ${TABLE}."HOURS_BETWEEN_PUBLISHED_TO_APPROVED" ;;
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################

  dimension: is_payroll_submitted {
    type: yesno
    description: "Boolean flag to identify whether a payroll has been SUBMITTED by client at least one time. A GP Payroll is considered submitted when the action is SUBMIT_REPORT"
    sql: coalesce(${first_payroll_submitted_date} is not null, false) ;;
  }

  dimension: is_payroll_published {
    type: yesno
    description: "Boolean flag to identify whether a payroll has been PUBLISHED at least one time. A GP Payroll is considered published when the action is APPROVE"
    sql: coalesce(${first_payroll_published_date} is not null, false) ;;
  }

  dimension: is_parallel_payroll {
    type: yesno
    description: "YES when the payroll type is PARALLEL"
    sql: coalesce(${payroll_event_type} = 'PARALLEL', false) ;;
  }

  dimension: is_payroll_approved {
    type: yesno
    description: "Boolean flag to identify whether a payroll has been APPROVED by client at least one time. A GP Payroll is considered approved when the action is SELF_PAYMENT or DEEL_PAYMENT"
    sql: coalesce(${first_payroll_approved_date} is not null, false) ;;
  }

  dimension: hours_between_submitted_to_approved {
    type: number
    group_label: "Time Difference Between Payroll Status"
    description: "Difference in hours between the date the client submitted the payroll report and the date the client approved the payroll event"
    sql: ${hours_between_submitted_to_prm_uploaded}+${hours_between_prm_uploaded_to_published}+${hours_between_published_to_approved} ;;
  }


##################
#--- MEASURES ---#
##################

  measure: count {
    description: "Count of total payroll event"
    type: count
    drill_fields: []
  }

}
