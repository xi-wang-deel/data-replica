view: shield_driver_tree {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revenue_driver_tree.shield_driver_tree
    -- if prod -- analytics.dbt_revenue_driver_tree.shield_driver_tree
    ;;

  dimension: analysed_month {
    type: string
    sql: ${TABLE}."MTH_TO_ANALYSE" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: level_1 {
    type: string
    sql: ${TABLE}."LEVEL_1" ;;
  }

  dimension: level_2 {
    type: string
    sql: ${TABLE}."LEVEL_2" ;;
  }

  dimension: level_3 {
    type: string
    sql: ${TABLE}."LEVEL_3" ;;
  }

  measure: m_contracts_count {
    type: sum
    sql: ${TABLE}."COUNT_NUMBER_OF_CONTRACTS" ;;
  }

  measure: m_pct_of_contracts {
    type: percent_of_total
    sql: ${m_contracts_count} ;;
  }

  measure: m_avg_previous_revenue {
    type: average
    sql: ${TABLE}."PREV_REVENUE" ;;
  }

  measure: m_avg_revenue {
    type: average
    sql: ${TABLE}."REVENUE" ;;
  }

  measure: m_revenue_impact {
    type: sum
    sql: ${TABLE}."REVENUE_IMPACT" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

}
