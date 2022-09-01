view: upselling_deel_premium {
  sql_table_name: "DBT_PRODUCT"."UPSELLING_DEEL_PREMIUM"
    ;;

  dimension: assessment {
    type: string
    sql: ${TABLE}."ASSESSMENT" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: deel_premium_activated {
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
    sql: CAST(${TABLE}."DEEL_PREMIUM_ACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: event_name {
    type: string
    sql: ${TABLE}."EVENT_NAME" ;;
  }

  dimension_group: event_timestamp {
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
    sql: ${TABLE}."EVENT_TIMESTAMP" ;;
  }

  dimension: global_parameter_account {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_ACCOUNT" ;;
  }

  dimension: global_parameter_profile_id {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_PROFILE_ID" ;;
  }

  dimension: global_parameter_user_id {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_USER_ID" ;;
  }

  dimension: heap_domain {
    type: string
    sql: ${TABLE}."HEAP_DOMAIN" ;;
  }

  dimension: heap_event_id {
    type: number
    sql: ${TABLE}."HEAP_EVENT_ID" ;;
  }

  dimension: parameter_slide_name {
    type: string
    sql: ${TABLE}."PARAMETER_SLIDE_NAME" ;;
  }

  dimension: plan {
    type: string
    sql: ${TABLE}."PLAN" ;;
  }

  dimension: premium_contract_after_click {
    type: number
    sql: ${TABLE}."PREMIUM_CONTRACT_AFTER_CLICK" ;;
  }

dimension_group: revenue_date {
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
    sql: ${TABLE}."REVENUE_DATE" ;;
  }

  dimension: revenue_in_usd {
    type: number
    sql: ${TABLE}."REVENUE_IN_USD" ;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: [parameter_slide_name, event_name]
  }

  measure: unique_clicks_on_upselling {
    type: count_distinct
    sql: ${heap_event_id} ;;
    drill_fields: [parameter_slide_name, event_name]
  }

  measure: premium_contracts_from_upselling {
    type: count_distinct
    sql: ${premium_contract_after_click} ;;
    drill_fields: [parameter_slide_name, event_name]
  }

  measure: deel_premium_revenue {
    type: sum
    value_format: "$0.00"
    sql: ${revenue_in_usd} ;;
    drill_fields: [parameter_slide_name, event_name]
  }

}
