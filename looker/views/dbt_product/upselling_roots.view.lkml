view: upselling_roots {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.upselling_roots
    -- if prod -- analytics.dbt_product.upselling_roots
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
