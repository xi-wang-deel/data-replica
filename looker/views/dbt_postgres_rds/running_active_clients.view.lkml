view: active_clients {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.running_active_clients
    -- if prod -- analytics.dbt_postgres_rds.running_active_clients
    ;;

  dimension: running_30d_active_clients {
    type: number
    description: "The number of unique active clients in the last 30 days, from 'window_start_30d' to 'window_end' date"
    sql: ${TABLE}."RUNNING_30D_ACTIVE_CLIENTS" ;;
  }

  dimension: running_14d_active_clients {
    type: number
    description: "The number of unique active clients in the last 14 days, from 'window_start_14d' to 'window_end' date"
    sql: ${TABLE}."RUNNING_14D_ACTIVE_CLIENTS" ;;
  }

  dimension: running_7d_active_clients {
    type: number
    description: "The number of unique active clients in the last 7 days, from 'window_start_7d' to 'window_end' date"
    sql: ${TABLE}."RUNNING_7D_ACTIVE_CLIENTS" ;;
  }

  dimension: running_30d_insights_enabled_active_clients {
    group_label: "Insights enabled"
    type: number
    sql: ${TABLE}.running_30d_insights_enabled_active_clients ;;
    description: "The number of unique insight enabled active clients in the last 30 days"
  }

  dimension: running_14d_insights_enabled_active_clients {
    group_label: "Insights enabled"
    type: number
    sql: ${TABLE}.running_14d_insights_enabled_active_clients ;;
    description: "The number of unique insight enabled active clients in the last 14 days"
  }

  dimension: running_7d_insights_enabled_active_clients {
    group_label: "Insights enabled"
    type: number
    sql: ${TABLE}.running_7d_insights_enabled_active_clients ;;
    description: "The number of unique insight enabled active clients in the last 7 days"
  }

  dimension: date {
    type: date
    primary_key: yes
    sql: ${TABLE}."WINDOW_END_DATE" ;;
    description: "The last date, which rolling calculation takes to calculate the distinct count of clients for each date in the past 30 days."
  }

  dimension_group: window_end {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."WINDOW_END_DATE" ;;
    description: "The last date, which rolling calculation takes to calculate the distinct count of clients for each date in the past 30 days."
  }

  dimension_group: window_start_30d {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."WINDOW_START_DATE_30D" ;;
    description: "The first date, which the 30day-rolling calculation takes to calculate the distinct count of clients for each date."
  }

  dimension_group: window_start_14d {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."WINDOW_START_DATE_14D" ;;
    description: "The first date, which the 14day-rolling calculation takes to calculate the distinct count of clients for each date."
  }

  dimension_group: window_start_7d {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."WINDOW_START_DATE_7D" ;;
    description: "The first date, which the 7day-rolling calculation takes to calculate the distinct count of clients for each date."
  }

  measure: running_count_active_clients_30d {
    type: average
    sql: ${running_30d_active_clients};;
    value_format: "0"
    description: "The number of active clients in the past 30 days. It works on the date-level, in the case of using week/month, etc., it shows the moving 30d average."
  }

  measure: running_count_active_clients_14d {
    type: average
    sql: ${running_14d_active_clients};;
    value_format: "0"
    description: "The number of active clients in the past 14 days. It works on the date-level, in the case of using week/month, etc., it shows the moving 14d average."
  }

  measure: running_count_active_clients_7d {
    type: average
    sql: ${running_7d_active_clients};;
    value_format: "0"
    description: "The number of active clients in the past 7 days. It works on the date-level, in the case of using week/month, etc., it shows the moving 7d average."
  }

  measure: running_count_insights_enabled_active_clients_30d {
    group_label: "Insights enabled"
    type: average
    sql: ${running_30d_insights_enabled_active_clients};;
    value_format: "0"
    description: "The number of insight enabled active clients in the past 30 days. It works on the date-level, in the case of using week/month, etc., it shows the moving 30d average."
  }

  measure: running_count_insights_enabled_active_clients_14d {
    group_label: "Insights enabled"
    type: average
    sql: ${running_14d_insights_enabled_active_clients};;
    value_format: "0"
    description: "The number of insight enabled active clients in the past 14 days. It works on the date-level, in the case of using week/month, etc., it shows the moving 14d average."
  }

  measure: running_count_insights_enabled_active_clients_7d {
    group_label: "Insights enabled"
    type: average
    sql: ${running_7d_insights_enabled_active_clients};;
    value_format: "0"
    description: "The number of insight enabled active clients in the past 7 days. It works on the date-level, in the case of using week/month, etc., it shows the moving 7d average."
  }
}
