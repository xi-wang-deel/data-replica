view: fact_deel_employment_payroll_cycles {
  sql_table_name: "DBT_DEEL_EMPLOYMENT"."FACT_DEEL_EMPLOYMENT_PAYROLL_CYCLES" ;;

  dimension_group: calendar_updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CALENDAR_UPDATED_AT" ;;
  }
  dimension: cycle_action_state {
    type: string
    sql: ${TABLE}."CYCLE_ACTION_STATE" ;;
  }
  dimension_group: cycle_end {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CYCLE_END_DATE" ;;
  }
  dimension_group: cycle_lock {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CYCLE_LOCK_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: cycle_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CYCLE_START_DATE" ;;
  }
  dimension: cycle_state {
    type: string
    sql: ${TABLE}."CYCLE_STATE" ;;
  }
  dimension: cycle_type {
    type: string
    sql: ${TABLE}."CYCLE_TYPE" ;;
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
    description: "This indicates whether the cycle is for GP, EOR, or PEO."
  }

  dimension: days_till_expected_payroll_approval {
    type: number
    sql: ${TABLE}."DAYS_TILL_EXPECTED_PAYROLL_APPROVAL" ;;
  }
  dimension: days_till_expected_payroll_submission {
    type: number
    sql: ${TABLE}."DAYS_TILL_EXPECTED_PAYROLL_SUBMISSION" ;;
  }
  dimension_group: expected_pay {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."EXPECTED_PAY_DATE" ;;
  }
  dimension_group: expected_payment_receipt {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."EXPECTED_PAYMENT_RECEIPT_DATE" ;;
  }
  dimension_group: expected_payroll_approval {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."EXPECTED_PAYROLL_APPROVAL_DATE" ;;
  }
  dimension_group: expected_payroll_funding {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."EXPECTED_PAYROLL_FUNDING_DATE" ;;
  }
  dimension_group: expected_payroll_processing {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."EXPECTED_PAYROLL_FUNDING_DATE" ;;
  }
  dimension_group: expected_payroll_submission {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."EXPECTED_PAYROLL_SUBMISSION_DATE" ;;
  }
  dimension_group: expected_payslips_published {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."EXPECTED_PAYSLIPS_PUBLISHED_DATE" ;;
  }
  dimension_group: first_payroll_approved {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_PAYROLL_APPROVED_AT" ;;
  }
  dimension_group: first_payroll_processed {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_PAYROLL_APPROVED_AT" ;;
  }
  dimension_group: first_payroll_submitted {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_PAYROLL_SUBMITTED_AT" ;;
  }
  dimension: icp_id {
    type: number
    sql: ${TABLE}."ICP_ID" ;;
  }
  dimension: is_payroll_entity_setting_active {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_SETTING_ACTIVE" ;;
  }
  dimension_group: last_payroll_approved {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."LAST_PAYROLL_APPROVED_AT" ;;
  }
  dimension_group: last_payroll_processed {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."LAST_PAYROLL_SUBMITTED_AT" ;;
  }
  dimension_group: last_payroll_submitted {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."LAST_PAYROLL_SUBMITTED_AT" ;;
  }
  dimension: payroll_approval_datediff {
    type: number
    sql: ${TABLE}."PAYROLL_APPROVAL_DATEDIFF" ;;
  }
  dimension: payroll_approval_status {
    type: string
    sql: ${TABLE}."PAYROLL_APPROVAL_STATUS" ;;
  }
  dimension: payroll_calendar_id {
    type: string
    sql: ${TABLE}."PAYROLL_CALENDAR_ID" ;;
  }
  dimension: payroll_cycle_reference {
    type: string
    sql: ${TABLE}."PAYROLL_CYCLE_REFERENCE" ;;
  }
  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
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
  dimension: payroll_submission_datediff {
    type: number
    sql: ${TABLE}."PAYROLL_SUBMISSION_DATEDIFF" ;;
  }
  dimension: payroll_submission_status {
    type: string
    sql: ${TABLE}."PAYROLL_SUBMISSION_STATUS" ;;
  }
  measure: count {
    type: count
  }
}
