view: upselling_deel_advance {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.upselling_deel_advance
    -- if prod -- analytics.dbt_product.upselling_deel_advance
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

  measure: count {
    type: count
    drill_fields: []
  }

  measure: total_events {
    type: sum
    sql: ${TABLE}."TOTAL_EVENTS" ;;
  }

  measure: converted_contractors {
    type: sum
    sql: ${TABLE}."CONVERTED_CONTRACTORS" ;;
  }

  measure: revenue_in_usd {
    type: sum
    value_format: "$#,##0.00"
    sql: ${TABLE}."REVENUE_IN_USD" ;;
  }
}
