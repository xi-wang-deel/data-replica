view: upselling_background_checks {
  sql_table_name: "DBT_PRODUCT"."UPSELLING_BACKGROUND_CHECKS"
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

  measure: converted_organizations {
    type: sum
    sql: ${TABLE}."CONVERTED_ORGANIZATIONS" ;;
  }

  measure: revenue_in_usd {
    type: sum
    value_format: "$#,##0.00"
    sql: ${TABLE}."REVENUE_IN_USD" ;;
  }
}