view: active_clients_30d {
  sql_table_name: "DBT_POSTGRES_RDS"."RUNNING_30D_ACTIVE_CLIENTS" ;;

  dimension: running_30d_active_clients {
    type: number
    sql: ${TABLE}."RUNNING_30D_ACTIVE_CLIENTS" ;;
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

  dimension_group: window_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."WINDOW_START_DATE" ;;
    description: "The first date, which rolling calculation takes to calculate the distinct count of clients for each date."
  }

  measure: running_count_active_clients_30d {
    type: average
    sql: ${running_30d_active_clients};;
    value_format: "0"
    description: "The number of active clients in the past 30 days. It works on the date-level, in the case of using week/month, etc., it shows the moving 30d average."
  }
}
