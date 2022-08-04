view: fact_eor_healthcare_events {
  sql_table_name: "DBT_EOR"."FACT_EOR_HEALTHCARE_EVENTS"
    ;;

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  # dimension: premium_paid {
  #   type: number
  #   sql: ${TABLE}."PREMIUM_PAID" ;;
  # }

  # dimension: premium_paid_usd {
  #   type: number
  #   sql: ${TABLE}."PREMIUM_PAID_USD" ;;
  # }

  dimension: employee_selected_health_plan_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_SELECTED_HEALTH_PLAN_ID" ;;
  }

  # dimension: revenue_premium_share_usd {
  #   type: number
  #   sql: ${TABLE}."REVENUE_PREMIUM_SHARE_USD" ;;
  # }

  dimension_group: event_timestamp {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."EVENT_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: event_type {
    type: string
    sql: ${TABLE}."EVENT_TYPE" ;;
  }

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: last_ingest_month {
    type: date
    sql: max(case when ${event_type} in ('change_of_enrolment','ongoing_enrolment','first_enrolment') then date_trunc('month',CAST(${TABLE}."EVENT_TIMESTAMP" AS TIMESTAMP_NTZ)) end) ;;
    drill_fields: []
  }

  measure: count_enrolled {
    type: count_distinct
    sql: case when ${event_type} in ('change_of_enrolment','ongoing_enrolment','first_enrolment') then ${eor_contract_id} end ;;
    drill_fields: []
  }

  measure: premium_paid {
    type: sum
    sql: ${TABLE}."PREMIUM_PAID" ;;
    drill_fields: []
  }

  measure: premium_paid_usd {
    type: sum
    sql: ${TABLE}."PREMIUM_PAID_USD" ;;
    drill_fields: []
  }

  measure: revenue_premium_share_usd {
    type: sum
    sql: ${TABLE}."REVENUE_PREMIUM_SHARE_USD" ;;
    drill_fields: []
  }

}
