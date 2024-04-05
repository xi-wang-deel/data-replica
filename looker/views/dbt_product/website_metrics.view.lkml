view: website_metrics {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.website_metrics
    -- if prod -- analytics.dbt_product.website_metrics
    ;;

  dimension_group: date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
  }

  dimension: initial_landing_page_demos {
    type: number
    sql: ${TABLE}."INITIAL_LANDING_PAGE_DEMOS" ;;
  }

  dimension: initial_landing_page_sessions {
    type: number
    sql: ${TABLE}."INITIAL_LANDING_PAGE_SESSIONS" ;;
  }

  dimension: total_core_pageviews {
    type: number
    sql: ${TABLE}."TOTAL_CORE_PAGEVIEWS" ;;
  }

  dimension: total_core_sessions {
    type: number
    sql: ${TABLE}."TOTAL_CORE_SESSIONS" ;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: []
  }

  measure: initial_landing_page_demos_number {
    label: "Total Demos (CVR)"
    type: max
    sql: ${TABLE}."INITIAL_LANDING_PAGE_DEMOS" ;;
  }

  measure: initial_landing_page_sessions_number {
    label: "Total Sessions (CVR)"
    type: max
    sql: ${TABLE}."INITIAL_LANDING_PAGE_SESSIONS" ;;
  }

  measure: total_core_pageviews_number {
    label: "Total Pageviews (Pageviews per Session)"
    type: max
    sql: ${TABLE}."TOTAL_CORE_PAGEVIEWS" ;;
  }

  measure: total_core_sessions_number {
    label: "Total Sessions (Pageviews per Session)"
    type: max
    sql: ${TABLE}."TOTAL_CORE_SESSIONS" ;;
  }

  measure: core_website_conversion_rate {
    label: "Core Website - Conversion Rate"
    type: max
    value_format: "0.00\%"
    sql: (${initial_landing_page_demos} / NULLIF(${initial_landing_page_sessions},0))*100 ;;
  }

  measure: pageviews_per_session {
    label: "Page views pers session"
    type: max
    value_format: "0.00"
    sql: ${total_core_pageviews} / NULLIF(${total_core_sessions},0) ;;
  }

}
