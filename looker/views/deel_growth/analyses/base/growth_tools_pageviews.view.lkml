view: growth_tools_pageviews {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.growth_tools_pageviews
    -- if prod -- analytics.dbt_product.growth_tools_pageviews
    ;;

  dimension: heap_browser {
    type: string
    sql: ${TABLE}."HEAP_BROWSER" ;;
  }

  dimension: heap_city {
    type: string
    sql: ${TABLE}."HEAP_CITY" ;;
  }

  dimension: heap_country {
    type: string
    sql: ${TABLE}."HEAP_COUNTRY" ;;
  }

  dimension: heap_device_type {
    type: string
    sql: ${TABLE}."HEAP_DEVICE_TYPE" ;;
  }

  dimension: heap_domain {
    type: string
    sql: ${TABLE}."HEAP_DOMAIN" ;;
  }

  dimension: heap_domain_query {
    type: string
    sql: ${TABLE}."HEAP_DOMAIN_QUERY" ;;
  }

  dimension: heap_event_id {
    type: number
    sql: ${TABLE}."HEAP_EVENT_ID" ;;
  }

  dimension: heap_ip {
    type: string
    sql: ${TABLE}."HEAP_IP" ;;
  }

  dimension: heap_landing_page {
    type: string
    sql: ${TABLE}."HEAP_LANDING_PAGE" ;;
  }

  dimension: heap_landing_page_query {
    type: string
    sql: ${TABLE}."HEAP_LANDING_PAGE_QUERY" ;;
  }

  dimension: heap_library {
    type: string
    sql: ${TABLE}."HEAP_LIBRARY" ;;
  }

  dimension: heap_operation_system {
    type: string
    sql: ${TABLE}."HEAP_OPERATION_SYSTEM" ;;
  }

  dimension: heap_page_hash {
    type: string
    sql: ${TABLE}."HEAP_PAGE_HASH" ;;
  }

  dimension: heap_page_path {
    type: string
    sql: ${TABLE}."HEAP_PAGE_PATH" ;;
  }

  dimension: heap_page_title {
    type: string
    sql: ${TABLE}."HEAP_PAGE_TITLE" ;;
  }

  dimension: heap_previous_page {
    type: string
    sql: ${TABLE}."HEAP_PREVIOUS_PAGE" ;;
  }

  dimension: heap_referrer {
    type: string
    sql: ${TABLE}."HEAP_REFERRER" ;;
  }

  dimension: heap_region {
    type: string
    sql: ${TABLE}."HEAP_REGION" ;;
  }

  dimension: heap_session_id {
    type: number
    sql: ${TABLE}."HEAP_SESSION_ID" ;;
  }

  dimension_group: heap_session_timestamp {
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
    sql: ${TABLE}."HEAP_SESSION_TIMESTAMP" ;;
  }

  dimension: heap_user_id {
    type: number
    sql: ${TABLE}."HEAP_USER_ID" ;;
  }

  dimension: heap_utm_campaign {
    type: string
    sql: ${TABLE}."HEAP_UTM_CAMPAIGN" ;;
  }

  dimension: heap_utm_content {
    type: string
    sql: ${TABLE}."HEAP_UTM_CONTENT" ;;
  }

  dimension: heap_utm_medium {
    type: string
    sql: ${TABLE}."HEAP_UTM_MEDIUM" ;;
  }

  dimension: heap_utm_source {
    type: string
    sql: ${TABLE}."HEAP_UTM_SOURCE" ;;
  }

  dimension: heap_utm_term {
    type: string
    sql: ${TABLE}."HEAP_UTM_TERM" ;;
  }

  dimension_group: pageview_timestamp {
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
    sql: ${TABLE}."PAGEVIEW_TIMESTAMP" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
