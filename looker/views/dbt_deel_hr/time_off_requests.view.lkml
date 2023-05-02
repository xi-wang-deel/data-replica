view: time_off_requests {
  sql_table_name: "DBT_DEEL_TIME_OFF"."TIME_OFF_REQUESTS"
    ;;

  dimension_group: accrual {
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
    sql: ${TABLE}."ACCRUAL_DATE";;
  }

  dimension_group: approval_last_updated {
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
    sql: ${TABLE}."APPROVAL_LAST_UPDATED_AT";;
  }

  dimension: approval_rule_id {
    type: number
    sql: ${TABLE}."APPROVAL_RULE_ID" ;;
  }

  dimension: approval_status {
    type: string
    sql: ${TABLE}."APPROVAL_STATUS" ;;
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

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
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

  dimension_group: expiration {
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
    sql: ${TABLE}."EXPIRATION_DATE";;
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

  dimension: policy_id {
    type: number
    sql: ${TABLE}."POLICY_ID" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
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

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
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
    sql: ${TABLE}."WORKER_TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
