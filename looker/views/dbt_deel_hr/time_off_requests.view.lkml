view: time_off_requests {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_time_off.time_off_requests
    -- if prod -- analytics.dbt_deel_time_off.time_off_requests
    ;;

  dimension_group: approved_at {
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
    sql: ${TABLE}."APPROVED_AT";;
  }

  dimension: approval_rule_id {
    type: number
    sql: ${TABLE}."APPROVAL_RULE_ID" ;;
  }

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT";;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TIME_OFF_TYPE" ;;
  }

  dimension_group: event {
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
    sql: ${TABLE}."EVENT_DATE";;
  }

  dimension: is_client_profile {
    type: yesno
    sql: ${TABLE}."IS_CLIENT_PROFILE" ;;
  }

  dimension: is_hris_profile {
    type: yesno
    sql: ${TABLE}."IS_HRIS_PROFILE" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: policy_country {
    type: string
    sql: ${TABLE}."POLICY_COUNTRY" ;;
  }

  dimension: policy_id {
    type: number
    sql: ${TABLE}."POLICY_ID" ;;
  }

  dimension: requestor_profile_id {
    type: number
    sql: ${TABLE}."REQUESTOR_PROFILE_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: time_off_description {
    type: string
    sql: ${TABLE}."TIME_OFF_DESCRIPTION" ;;
  }

  dimension_group: start_date {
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
    sql: ${TABLE}."START_DATE";;
  }

  dimension_group: end_date {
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
    sql: ${TABLE}."END_DATE";;
  }

  dimension: time_off_event_id {
    type: number
    sql: ${TABLE}."TIME_OFF_EVENT_ID" ;;
  }

  dimension: time_off_granted_amount {
    type: number
    sql: ${TABLE}."TIME_OFF_GRANTED_AMOUNT" ;;
  }

  dimension: time_off_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."TIME_OFF_ID" ;;
  }

  dimension: time_off_request_amount {
    type: number
    sql: ${TABLE}."TIME_OFF_REQUEST_AMOUNT" ;;
  }

  dimension_group: tracking_period {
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
    sql: ${TABLE}."TRACKING_PERIOD";;
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}."UPDATED_AT";;
  }

  dimension: worker_country {
    type: string
    sql: ${TABLE}."WORKER_COUNTRY" ;;
  }

  dimension: worker_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }

  dimension: days_to_approve_request {
    type: duration_day
    sql_start: ${created_date} ;;
    sql_end: ${approved_at_date} ;;
  }

  dimension: is_start_or_end_date_half_day {
    type: yesno
    sql:is_integer(${time_off_request_amount}) ;;
    description: "Flag indicating whether start or end date is a half day."
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: average_days_to_approve_request {
    type: average
    value_format: "0.00"
    sql: ${days_to_approve_request}  ;;
  }

  measure: total_days_requested {
    type: sum
    sql: ${time_off_request_amount} ;;
    drill_fields: [time_off_id, requestor_profile_id, created_date, type, time_off_description, count_time_off_requests, time_off_request_amount, total_days_requested]
    description: "Sum of days requested"
  }

  measure: count_time_off_requests {
    type: count_distinct
    sql: ${time_off_id} ;;
    drill_fields: [time_off_id, requestor_profile_id, created_date, type, time_off_description, count_time_off_requests, time_off_request_amount, total_days_requested]
    description: "Total number of time off requests"
  }
}
