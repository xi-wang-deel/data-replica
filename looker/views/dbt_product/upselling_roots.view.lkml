view: upselling_roots {
  sql_table_name: "DBT_PRODUCT"."UPSELLING_ROOTS"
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


##### MEASURES #####


  measure: total_events {
    type: sum
    sql: ${TABLE}."TOTAL_EVENTS" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
