view: fact_eor_employee_onboarding_logs {
  sql_table_name: "DBT_EOR"."FACT_EOR_EMPLOYEE_ONBOARDING_LOGS"
    ;;

  dimension: actioner_email {
    type: string
    sql: ${TABLE}."ACTIONER_EMAIL" ;;
  }

  dimension: actioner_user_id {
    type: number
    sql: ${TABLE}."ACTIONER_USER_ID" ;;
  }

  dimension: duration_in_hours {
    type: number
    sql: ${TABLE}."DURATION_IN_HOURS" ;;
  }

  dimension: duration_in_minutes {
    type: number
    sql: ${TABLE}."DURATION_IN_MINUTES" ;;
  }

  dimension: event_name {
    type: string
    sql: ${TABLE}."EVENT_NAME" ;;
  }

  dimension: next_id {
    type: number
    sql: ${TABLE}."NEXT_ID" ;;
  }

  dimension: next_status {
    type: string
    sql: ${TABLE}."NEXT_STATUS" ;;
  }

  dimension: unique_key {
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension_group: next_status_timestamp {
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
    sql: CAST(${TABLE}."NEXT_STATUS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: onboarding_flow_id {
    type: number
    sql: ${TABLE}."ONBOARDING_FLOW_ID" ;;
  }

  dimension: previous_id {
    type: number
    sql: ${TABLE}."PREVIOUS_ID" ;;
  }

  dimension: previous_status {
    type: string
    sql: ${TABLE}."PREVIOUS_STATUS" ;;
  }

  dimension_group: previous_status_timestamp {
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
    sql: CAST(${TABLE}."PREVIOUS_STATUS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: [event_name]
  }
}
