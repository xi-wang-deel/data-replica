view: fact_user_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_user_activity
    -- if prod -- analytics.dbt_product.fact_user_activity
    ;;

  dimension_group: reporting {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."REPORTING_DATE" ;;
  }

  dimension: count_blocked_users {
    type: number
    sql: ${TABLE}."COUNT_BLOCKED_USERS" ;;
  }

  dimension: count_users {
    type: number
    sql: ${TABLE}."COUNT_USERS" ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  #### MEASURES ####

  measure: count {
    type: count
  }

  measure: number_users {
    type: sum
    sql: ${TABLE}."COUNT_USERS" ;;
  }

  measure: number_blocked_users {
    type: sum
    sql: ${TABLE}."COUNT_BLOCKED_USERS" ;;
  }

}
