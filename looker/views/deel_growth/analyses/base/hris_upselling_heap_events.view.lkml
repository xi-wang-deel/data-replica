view: hris_upselling_heap_events {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.hris_upselling_heap_events
    -- if prod -- analytics.dbt_product.hris_upselling_heap_events
    ;;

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

  dimension: heap_page_path {
    type: string
    sql: ${TABLE}."HEAP_PAGE_PATH" ;;
  }

  dimension: parameter_organization_id {
    type: string
    sql: ${TABLE}."PARAMETER_ORGANIZATION_ID" ;;
  }

  dimension: parameter_product {
    type: string
    sql: ${TABLE}."PARAMETER_PRODUCT" ;;
  }

  dimension: parameter_slide_name {
    type: string
    sql: ${TABLE}."PARAMETER_SLIDE_NAME" ;;
  }

  dimension: parameter_source {
    type: string
    sql: ${TABLE}."PARAMETER_SOURCE" ;;
  }

  dimension: upselling_flow {
    type: string
    sql: ${TABLE}."UPSELLING_FLOW" ;;
  }

  dimension: funnel_steps {
    type: string
    sql: ${TABLE}."FUNNEL_STEPS" ;;
  }

  dimension: funnel_steps_number {
    type: number
    sql: ${TABLE}."FUNNEL_STEPS_NUMBER" ;;
  }

##### MEASURES #####


  measure: count {
    type: count
    drill_fields: [parameter_slide_name, event_name]
  }

  measure: distinctusers {
    type: count_distinct
    label: "Distinct Users"
    sql: ${global_parameter_user_id} ;;
    drill_fields: [parameter_slide_name, event_name]
  }

  measure: count_distinct_visualisations {
    type: count_distinct
    label: "Users who saw any Upselling HRIS flow"
    sql: case when funnel_steps = 'Banner or Card - Visualised' then ${global_parameter_user_id} end ;;
    drill_fields: [parameter_slide_name, event_name]
  }

  measure: count_distinct_demos {
    type: count_distinct
    label: "Users who booked a Demo"
    sql: case when funnel_steps = 'Demo booked' then ${global_parameter_user_id} end ;;
    drill_fields: [parameter_slide_name, event_name]
  }

  measure: conversion_rate {
    type: number
    label: "Upselling Conversion rate %"
    value_format: "0.0%"
    sql: ${count_distinct_demos} / nullif(${count_distinct_visualisations},0);;
    drill_fields: [parameter_slide_name, event_name]
  }

}
