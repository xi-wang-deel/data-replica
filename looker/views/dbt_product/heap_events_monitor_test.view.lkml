view: heap_events_monitor_test {
  sql_table_name: "DBT_PRODUCT"."HEAP_EVENTS_MONITOR_TEST"
    ;;

  dimension: count_distinct_events {
    type: number
    sql: ${TABLE}."COUNT_DISTINCT_EVENTS" ;;
  }

  dimension_group: date_day {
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
    sql: ${TABLE}."DATE_DAY" ;;
  }

  dimension: event_table_name {
    type: string
    sql: ${TABLE}."EVENT_TABLE_NAME" ;;
  }

  measure: count {
    type: count
    drill_fields: [event_table_name]
  }
}
