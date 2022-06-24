view: saas_driver_tree {
  sql_table_name: "DBT_REVENUE_DRIVER_TREE"."SAAS_DRIVER_TREE"
    ;;

  dimension_group: analysed_month {
    type: time
    timeframes: [
      raw,
      date,
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ANALYSED_MTH" ;;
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

  dimension: contracts_count {
    type: number
    sql: ${TABLE}."COUNT_NUMBER_OF_CONTRACTS" ;;
  }

  dimension: pct_of_contracts {
    type: number
    sql: ${TABLE}."PCT_OF_CONTRACTS" ;;
  }

  dimension: avg_previous_revenue {
    type: number
    sql: ${TABLE}."AVG_PREVIOUS_REVENUE" ;;
  }

  dimension: avg_revenue {
    type: number
    sql: ${TABLE}."AVG_REVENUE" ;;
  }

  dimension: net_change {
    type: number
    sql: ${TABLE}."NET_CHANGE" ;;
  }

  dimension: total_net_change_l1 {
    type: number
    sql: ${TABLE}."TOTAL_NET_CHANGE_L1" ;;
  }

  dimension: total_net_change {
    type: number
    sql: ${TABLE}."TOTAL_NET_CHANGE" ;;
  }

  measure: m_contracts_count {
    type: max
    sql: ${TABLE}."COUNT_NUMBER_OF_CONTRACTS" ;;
  }

  measure: m_pct_of_contracts {
    type: sum
    sql: ${TABLE}."PCT_OF_CONTRACTS" ;;
  }

  measure: m_avg_previous_revenue {
    type: max
    sql: ${TABLE}."AVG_PREVIOUS_REVENUE" ;;
  }

  measure: m_avg_revenue {
    type: max
    sql: ${TABLE}."AVG_REVENUE" ;;
  }

  measure: m_net_change {
    type: max
    sql: ${TABLE}."NET_CHANGE" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: m_total_net_change_l1 {
    type: max
    sql: ${TABLE}."TOTAL_NET_CHANGE_L1" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: m_total_net_change {
    type: max
    sql: ${TABLE}."TOTAL_NET_CHANGE" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

}
