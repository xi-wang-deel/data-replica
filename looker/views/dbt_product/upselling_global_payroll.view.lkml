view: upselling_global_payroll {
  sql_table_name: "DBT_PRODUCT"."UPSELLING_GLOBAL_PAYROLL"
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

  measure: converted_contracts {
    type: sum
    sql: ${TABLE}."CONVERTED_CONTRACTS" ;;
  }

  measure: revenue_in_usd {
    type: sum
    value_format: "$#,##0.00"
    sql: ${TABLE}."REVENUE_IN_USD" ;;
  }
}
