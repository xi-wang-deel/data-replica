view: growth_demos_booked {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.growth_demos_booked
    -- if prod -- analytics.dbt_product.growth_demos_booked
    ;;

  dimension: demo_scheduled_from {
    type: string
    sql: ${TABLE}."DEMO_SCHEDULED_FROM" ;;
  }

  dimension: demos_booked {
    type: number
    sql: ${TABLE}."DEMOS_BOOKED" ;;
  }

  dimension_group: event {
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
    sql: ${TABLE}."EVENT_DATE" ;;
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}."PRODUCT_NAME" ;;
  }

###### MEASURES #####

  measure: count {
    type: count
    drill_fields: [product_name]
  }

  measure: total_demos_booked {
    type: sum
    label: "Total Demos Booked"
    sql: ${demos_booked} ;;
    drill_fields: [product_name]
  }
}
