view: deel_hr_hris_change_requests {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_hr.deel_hr_hris_change_requests
    -- if prod -- analytics.dbt_deel_hr.deel_hr_hris_change_requests
    ;;

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: created_by_id {
    type: number
    sql: ${TABLE}."CREATED_BY_ID" ;;
  }
  dimension_group: email_sent_to_approvers {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."EMAIL_SENT_TO_APPROVERS_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: email_sent_to_creator {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."EMAIL_SENT_TO_CREATOR_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: email_sent_to_employee {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."EMAIL_SENT_TO_EMPLOYEE_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: hris_change_request_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."HRIS_CHANGE_REQUEST_ID" ;;
  }
  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}."HRIS_PROFILE_ID" ;;
  }
  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }
  dimension: on_deny_comment {
    type: string
    sql: ${TABLE}."ON_DENY_COMMENT" ;;
  }
  dimension: previous_value {
    type: string
    sql: ${TABLE}."PREVIOUS_VALUE" ;;
  }
  dimension_group: processed {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."PROCESSED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: processed_by_id {
    type: number
    sql: ${TABLE}."PROCESSED_BY_ID" ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }
  dimension: transaction_id {
    type: number
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }
  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: value {
    type: string
    sql: ${TABLE}."VALUE" ;;
  }
  dimension: minutes_change_request_to_be_approved {
    label: "# Minutes Change Request To Be Approved"
    description: "Number of minutes between the moment the change request was sent and the moment it was approved"
    type: number
    value_format: "0.00"
    sql: datediff('minute', ${created_raw}, ${processed_raw}) ;;
  }
  measure: avg_minutes_change_request_to_be_approved {
    type: average
    label: "Avg # Minutes Change Request To Be Approved"
    description: "Avg number of minutes between the moment the change request was sent and the moment it was approved"
    value_format: "0.00"
    sql: ${minutes_change_request_to_be_approved} ;;
  }
  measure: median_minutes_change_request_to_be_approved {
    type: median
    label: "Median # Minutes Change Request To Be Approved"
    description: "Median number of minutes between the moment the change request was sent and the moment it was approved"
    value_format: "0.00"
    sql: ${minutes_change_request_to_be_approved} ;;
  }
  measure: count_change_requests {
    type: count_distinct
    sql: ${hris_change_request_id} ;;
    drill_fields: [name, type, previous_value, value]
  }
}
