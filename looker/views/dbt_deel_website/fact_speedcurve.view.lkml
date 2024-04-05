view: fact_speedcurve {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_website.fact_speedcurve
    -- if prod -- analytics.dbt_deel_website.fact_speedcurve
    ;;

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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  measure: avg_cumulative_layout_shift {
    type: average
    sql: ${TABLE}."CUMULATIVE_LAYOUT_SHIFT" ;;
    value_format_name: decimal_1
  }

  measure: avg_first_contentful_paint_secs {
    type: average
    value_format_name: decimal_1
    sql: ${TABLE}."FIRST_CONTENTFUL_PAINT_SECS" ;;
  }

  measure: avg_largest_contentful_paint_secs {
    type: average
    sql: ${TABLE}."LARGEST_CONTENTFUL_PAINT_SECS" ;;
    value_format_name: decimal_1
  }

  dimension: site_name {
    type: string
    sql: ${TABLE}."SITE_NAME" ;;
  }

  measure: avg_speed_index {
    type: average
    sql: ${TABLE}."SPEED_INDEX_SECS" ;;
    value_format_name: decimal_1
  }

  measure: avg_time_to_interactive_secs {
    type: average
    sql: ${TABLE}."TIME_TO_INTERACTIVE_SECS" ;;
    value_format_name: decimal_1
  }

  measure: avg_total_blocking_time_secs {
    type: average
    sql: ${TABLE}."TOTAL_BLOCKING_TIME_SECS" ;;
    value_format_name: decimal_4
  }

  measure: avg_total_blocking_time_ms {
    type: average
    sql: ${TABLE}."TOTAL_BLOCKING_TIME_SECS" * 1000.0 ;;
    value_format_name: decimal_1
  }

  measure: avg_lighthouse_performance {
    type: average
    sql: ${TABLE}."LIGHTHOUSE_PERFORMANCE" ;;
    value_format_name: decimal_1
  }

  measure: count {
    type: count
    drill_fields: [site_name]
  }
}
