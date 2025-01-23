view: dbt_monitoring_alerts {

  sql_table_name:
    -- if dev -- dev_analytics.data_internal.dbt_monitoring_alerts
    -- if prod -- analytics.data_internal.dbt_monitoring_alerts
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

  dimension: compound_key {
    type: string
    sql: ${run_date} || ${model} ;;
  }

  dimension: is_anomaly {
    type: yesno
    sql: ${TABLE}."IS_ANOMALY" ;;
  }

  dimension: model {
    type: string
    sql: ${TABLE}."MODEL" ;;
    link: {
      label: "Model Deep-Dive"
      url: "https://deel.cloud.looker.com/dashboards/1526?Dbt+Run+Started+Date=30+day&Model={{ value }}"
    }
  }

  dimension: alert_within_14d {
    type: yesno
    sql: case when ${run_date} > current_date - 14 then 'Yes' else 'No' end ;;
  }

  dimension: alert_yesterday {
    type: yesno
    sql: case when ${run_date} = current_date - 1 then 'Yes' else 'No' end ;;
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
