view: fact_hris_termination_details {
  sql_table_name: "DBT_CONTRACTS"."FACT_HRIS_TERMINATION_DETAILS"
    ;;

  dimension: additional_details {
    type: string
    sql: ${TABLE}."ADDITIONAL_DETAILS" ;;
  }

  dimension: agent_profile_id {
    type: number
    sql: ${TABLE}."AGENT_PROFILE_ID" ;;
  }

  dimension: confirmed_client_notification {
    type: yesno
    sql: ${TABLE}."CONFIRMED_CLIENT_NOTIFICATION" ;;
  }

  dimension: confirmed_vacation_days_used {
    type: number
    sql: ${TABLE}."CONFIRMED_VACATION_DAYS_USED" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: created_at {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: desired_end {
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
    sql: CAST(${TABLE}."DESIRED_END_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: effective_from {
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
    sql: CAST(${TABLE}."EFFECTIVE_FROM" AS TIMESTAMP_NTZ) ;;
  }

  dimension: executed_by {
    type: number
    sql: ${TABLE}."EXECUTED_BY" ;;
  }

  dimension: is_voluntary {
    type: yesno
    sql: ${TABLE}."IS_VOLUNTARY" ;;
  }

  dimension_group: last_date_of_work {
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
    sql: CAST(${TABLE}."LAST_DATE_OF_WORK" AS TIMESTAMP_NTZ) ;;
  }

  dimension: payroll_type {
    type: string
    sql: ${TABLE}."PAYROLL_TYPE" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: responsibility_assignee {
    type: number
    sql: ${TABLE}."RESPONSIBILITY_ASSIGNEE" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: termination_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."TERMINATION_ID" ;;
  }

  dimension: termination_reason_id {
    type: number
    sql: ${TABLE}."TERMINATION_REASON_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
