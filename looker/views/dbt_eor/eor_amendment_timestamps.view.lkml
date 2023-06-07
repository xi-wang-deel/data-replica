view: eor_amendment_timestamps {
  sql_table_name: "DBT_EOR"."EOR_AMENDMENT_TIMESTAMPS"
    ;;

  dimension: actioner_email {
    type: string
    sql: ${TABLE}."ACTIONER_EMAIL" ;;
  }

  dimension: amendment_type {
    type: string
    sql: ${TABLE}."AMENDMENT_TYPE" ;;
  }

  dimension_group: cancelled {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."CANCELLED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ea_signed_by_employee {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."EA_SIGNED_BY_EMPLOYEE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ea_signed_by_eor {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."EA_SIGNED_BY_EOR_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_sow_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."EOR_SOW_ID" ;;
  }

  dimension_group: first_compensation_updated {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."FIRST_COMPENSATION_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_ea_opened {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."FIRST_EA_OPENED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_ea_sent {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."FIRST_EA_SENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_opened {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."FIRST_OPENED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_sow_sent {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."FIRST_SOW_SENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_sow_template_closed {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."FIRST_SOW_TEMPLATE_CLOSED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_sow_template_opened {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."FIRST_SOW_TEMPLATE_OPENED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_compensation_updated {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."LAST_COMPENSATION_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_ea_opened {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."LAST_EA_OPENED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_ea_sent {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."LAST_EA_SENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_opened {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."LAST_OPENED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_sow_sent {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."LAST_SOW_SENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_sow_template_closed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."LAST_SOW_TEMPLATE_CLOSED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_sow_template_opened {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."LAST_SOW_TEMPLATE_OPENED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: rejected {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."REJECTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: requester_email {
    type: string
    sql: ${TABLE}."REQUESTER_EMAIL" ;;
  }

  dimension: requester_name {
    type: string
    sql: ${TABLE}."REQUESTER_NAME" ;;
  }

  dimension_group: sow_signed_by_client {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."SOW_SIGNED_BY_CLIENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sow_signed_by_eor {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."SOW_SIGNED_BY_EOR_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: submitted {
    type: time
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: CAST(${TABLE}."SUBMITTED_AT" AS TIMESTAMP_NTZ) ;;
  }

# Durations - legal type specific

  dimension_group: from_client_submission_to_first_opened {
    type: duration
    group_label: "Duration metrics - legal specific"
    intervals: [second, minute, hour]
    sql_start: ${submitted_time} ;;
    sql_end: ${first_opened_time} ;;
    description: "Step 1.1: Duration from client submission to amendment request first opened. Applicable only to legal amendment type."
  }

  dimension_group: from_first_opened_to_first_sow_sent {
    type: duration
    group_label: "Duration metrics - legal specific"
    intervals: [second, minute, hour]
    sql_start: ${first_opened_time} ;;
    sql_end: ${first_sow_sent_time} ;;
    description: "Step 1.2: Duration from amendment request first opened to first sow sent. Applicable only to legal amendment type."
  }

# Durations - custom type specific

  dimension_group: from_client_submission_to_first_sow_template_opened {
    type: duration
    group_label: "Duration metrics - custom specific"
    intervals: [second, minute, hour]
    sql_start: ${submitted_time} ;;
    sql_end: ${first_sow_template_opened_time} ;;
    description: "Step 1.1: Duration from client submission to sow template first opened. Applicable only to custom amendment type."
  }

  dimension_group: from_first_sow_template_opened_to_first_sow_template_closed {
    type: duration
    group_label: "Duration metrics - custom specific"
    intervals: [second, minute, hour]
    sql_start: ${first_sow_template_opened_time} ;;
    sql_end: ${first_sow_template_closed_time} ;;
    description: "Step 1.2: Duration from sow template first opened to sow template first closed. Applicable only to custom amendment type."
  }

  dimension_group: from_first_sow_template_closed_to_first_sow_sent {
    type: duration
    group_label: "Duration metrics - custom specific"
    intervals: [second, minute, hour]
    sql_start: ${first_sow_template_closed_time} ;;
    sql_end: ${first_sow_sent_time} ;;
    description: "Step 1.3: Duration from sow template first closed to first sow sent. Applicable only to custom amendment type."
  }

  dimension_group: from_sow_signed_by_client_to_first_ea_opened {
    type: duration
    group_label: "Duration metrics - custom specific"
    intervals: [second, minute, hour]
    sql_start: ${sow_signed_by_client_time} ;;
    sql_end: ${first_ea_opened_time} ;;
    description: "Step 3.1: Duration from sow signed by client to first EA opened. Applicable only to custom amendment type."
  }

  dimension_group: from_first_ea_opened_to_first_ea_sent {
    type: duration
    group_label: "Duration metrics - custom specific"
    intervals: [second, minute, hour]
    sql_start: ${first_ea_opened_time} ;;
    sql_end: ${first_ea_sent_time} ;;
    description: "Step 3.2: Duration from first EA opened to first EA sent. Applicable only to custom amendment type."
  }

# Durations - general - all amendment types

  dimension_group: from_client_submission_to_ea_signed_by_eor {
    type: duration
    label: "Total processing time - submitted -> EA signed by EOR"
    group_label: "Duration metrics - all types"
    intervals: [second, minute, hour]
    sql_start: ${submitted_time} ;;
    sql_end: ${ea_signed_by_eor_time} ;;
    description: "Total processing time calculated from client submittion date to EA signed by EOR. Applicable only to all amendment types."
  }

  dimension_group: from_client_submission_to_rejected {
    type: duration
    label: "Total processing time - submitted -> rejected"
    group_label: "Duration metrics - all types"
    intervals: [second, minute, hour]
    sql_start: ${submitted_time} ;;
    sql_end: ${rejected_time} ;;
    description: "Total processing time calculated from client submittion date to rejection. Applicable only to all amendment types."
  }

  dimension_group: from_client_submission_to_cancelled {
    type: duration
    label: "Total processing time - submitted -> cancelled"
    group_label: "Duration metrics - all types"
    intervals: [second, minute, hour]
    sql_start: ${submitted_time} ;;
    sql_end: ${cancelled_time} ;;
    description: "Total processing time calculated from client submittion date to cancellation. Applicable only to all amendment types."
  }

# Durations - per step - all amendment types

  dimension_group: from_client_submission_to_first_sow_sent {
    type: duration
    label: "(1) From client submission to first SOW sent"
    group_label: "Duration metrics - all types"
    intervals: [second, minute, hour]
    sql_start: ${submitted_time} ;;
    sql_end: ${first_sow_sent_time} ;;
    description: "Step 1: Duration from client submission to first sow sent. Applicable only to all amendment types."
  }

  dimension_group: from_first_sow_sent_to_sow_signed_by_client {
    type: duration
    label: "(2) From first SOW sent to SOW signed by client"
    group_label: "Duration metrics - all types"
    intervals: [second, minute, hour]
    sql_start: ${first_sow_sent_time} ;;
    sql_end: ${sow_signed_by_client_time} ;;
    description: "Step 2: Duration from first SOW sent to SOW signed by client. Applicable only to all amendment types."
  }

  dimension_group: from_sow_signed_by_client_to_first_ea_sent {
    type: duration
    label: "(3) From SOW signed by client to first EA sent"
    group_label: "Duration metrics - all types"
    intervals: [second, minute, hour]
    sql_start: ${sow_signed_by_client_time} ;;
    sql_end: ${first_ea_sent_time} ;;
    description: "Step 3: Duration from SOW signed by client to first EA sent. Applicable only to all amendment types."
  }

  dimension_group: from_first_ea_sent_to_ea_signed_by_employee {
    type: duration
    label: "(4) From first EA sent to EA signed by employee"
    group_label: "Duration metrics - all types"
    intervals: [second, minute, hour]
    sql_start: ${first_ea_sent_time} ;;
    sql_end: ${ea_signed_by_employee_time} ;;
    description: "Step 4: Duration from first EA sent to EA signed by employee. Applicable only to all amendment types."
  }

  dimension_group: from_ea_signed_by_employee_to_ea_signed_by_eor {
    type: duration
    label: "(5) From EA signed by employee to EA signed by EOR"
    group_label: "Duration metrics - all types"
    intervals: [second, minute, hour]
    sql_start: ${ea_signed_by_employee_time} ;;
    sql_end: ${ea_signed_by_eor_time} ;;
    description: "Step 5: Duration from EA signed by employee to EA signed by EOR. Applicable only to all amendment types."
  }

}
