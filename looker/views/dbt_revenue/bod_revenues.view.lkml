view: bod_revenues {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revenue.bod_revenues
    -- if prod -- analytics.dbt_revenue.bod_revenues
    ;;

  dimension_group: revenue_d {
    type: time
    timeframes: [
      raw,
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MONTH" ;;
  }

  dimension: bod_category {
    type: string
    sql: ${TABLE}."BOD_CATEGORY_GROUP" ;;
  }

  measure: revenue_amount {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."REVENUE" ;;
  }

}
