view: deel_pto_requests {
  sql_table_name: "DBT_DEEL_PTO"."DEEL_PTO_REQUESTS" ;;
  drill_fields: [deel_pto_request_id]

  dimension: deel_pto_request_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."DEEL_PTO_REQUEST_ID" ;;
  }
  dimension: approver_profile_id {
    type: string
    sql: ${TABLE}."APPROVER_PROFILE_ID" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: end {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."END_DATE" ;;
  }
  dimension: deel_work_email {
    type: string
    sql: ${TABLE}."DEEL_WORK_EMAIL" ;;
  }
  dimension: is_pto {
    type: yesno
    sql: ${TABLE}."IS_PTO" ;;
  }
  dimension: is_public_holiday {
    type: yesno
    sql: ${TABLE}."IS_PUBLIC_HOLIDAY" ;;
  }
  dimension: original_approver_profile_id {
    type: string
    sql: ${TABLE}."ORIGINAL_APPROVER_PROFILE_ID" ;;
  }
  dimension: pto_status {
    type: string
    sql: ${TABLE}."PTO_STATUS" ;;
  }
  dimension: pto_type {
    type: string
    sql: ${TABLE}."PTO_TYPE" ;;
  }
  dimension: requestor_profile_id {
    type: string
    sql: ${TABLE}."REQUESTOR_PROFILE_ID" ;;
  }
  dimension: leave_reason {
    type: string
    sql: ${TABLE}."LEAVE_REASON" ;;
  }
  dimension_group: returned_early_on {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."RETURNED_EARLY_ON_DATE" ;;
  }
  dimension_group: start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."START_DATE" ;;
  }
  measure: count {
    type: count
    drill_fields: [deel_pto_request_id]
  }
}
