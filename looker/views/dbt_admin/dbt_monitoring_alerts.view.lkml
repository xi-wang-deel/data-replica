view: dbt_monitoring_alerts {
  sql_table_name: "DBT_ADMIN"."DBT_MONITORING_ALERTS"
    ;;

  measure: avg_execution_time_secs {
    type: min
    sql: ${TABLE}."AVG_EXECUTION_TIME_SECS" ;;
    value_format_name: decimal_1
  }

  measure: avg_execution_time_secs_last_14_d {
    type: min
    sql: ${TABLE}."AVG_EXECUTION_TIME_SECS_LAST_14D" ;;
    value_format_name: decimal_1
  }

  measure: daily_diff_secs {
    type: min
    sql: ${TABLE}."DAILY_DIFF_SECS" ;;
    value_format_name: decimal_1
  }

  measure: daily_diff_stddevs {
    type: min
    sql: ${TABLE}."DAILY_DIFF_STDDEVS" ;;
    value_format_name: decimal_1
  }

  dimension: model {
    type: string
    sql: ${TABLE}."MODEL" ;;
  }

  dimension_group: run {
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
    sql: ${TABLE}."RUN_DATE" ;;
  }

  measure: stddev_execution_time_secs_last_14_d {
    type: min
    sql: ${TABLE}."STDDEV_EXECUTION_TIME_SECS_LAST_14D" ;;
    value_format_name: decimal_1
  }

  measure: num_alerts {
    type: count
    drill_fields: []
  }
}
