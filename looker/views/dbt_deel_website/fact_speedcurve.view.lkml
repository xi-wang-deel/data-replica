view: fact_speedcurve {
  sql_table_name: "DBT_DEEL_WEBSITE"."FACT_SPEEDCURVE"
    ;;

  dimension_group: created_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: to_date(${TABLE}."CREATED_AT") ;;
  }

  measure: cumulative_layout_shift {
    hidden: yes
    type: sum
    sql: ${TABLE}."CUMULATIVE_LAYOUT_SHIFT" ;;
  }

  measure: avg_cumulative_layout_shift {
    type: number
    sql: 1.0 * ${cumulative_layout_shift} / nullif(${count}, 1) ;;
    value_format_name: decimal_1
  }

  measure: first_contentful_paint {
    hidden: yes
    type: sum
    sql: ${TABLE}."FIRST_CONTENTFUL_PAINT" ;;
  }

  measure: avg_first_contentful_paint {
    type: number
    sql: 1.0 * ${first_contentful_paint} / nullif(${count}, 1) ;;
    value_format_name: decimal_1
  }

  measure: largest_contentful_paint {
    hidden: yes
    type: sum
    sql: ${TABLE}."LARGEST_CONTENTFUL_PAINT" ;;
  }

  measure: avg_largest_contentful_paint {
    type: number
    sql: 1.0 * ${largest_contentful_paint} / nullif(${count}, 1) ;;
    value_format_name: decimal_1
  }

  dimension: site_name {
    type: string
    sql: ${TABLE}."SITE_NAME" ;;
  }

  measure: speed_index {
    hidden: yes
    type: sum
    sql: ${TABLE}."SPEED_INDEX" ;;
  }

  measure: avg_speed_index {
    type: number
    sql: 1.0 * ${speed_index} / nullif(${count}, 1) ;;
    value_format_name: decimal_1
  }

  measure: time_to_interactive {
    hidden: yes
    type: sum
    sql: ${TABLE}."TIME_TO_INTERACTIVE" ;;
  }

  measure: avg_time_to_interactive {
    type: number
    sql: 1.0 * ${time_to_interactive} / nullif(${count}, 1) ;;
    value_format_name: decimal_1
  }

  measure: total_blocking_time {
    hidden: yes
    type: sum
    sql: ${TABLE}."TOTAL_BLOCKING_TIME" ;;
  }

  measure: avg_total_blocking_time {
    type: number
    sql: 1.0 * ${total_blocking_time} / nullif(${count}, 1) ;;
    value_format_name: decimal_1
  }



  measure: count {
    type: count
    drill_fields: [site_name]
  }
}
