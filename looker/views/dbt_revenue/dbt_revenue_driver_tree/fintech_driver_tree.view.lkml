view: fintech_driver_tree {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revenue_driver_tree.fintech_driver_tree
    -- if prod -- analytics.dbt_revenue_driver_tree.fintech_driver_tree
    ;;

  dimension: analysed_month {
    type: string
    sql: ${TABLE}."MTH_TO_ANALYSE" ;;
  }

  dimension_group: analysed_period {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MTH_TO_ANALYSE_DATE" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: level_1 {
    type: string
    sql: ${TABLE}."LEVEL_1" ;;
  }

  dimension: level_2 {
    type: string
    sql: ${TABLE}."LEVEL_2" ;;
  }

  measure: revenue_usd {
    type: sum
    sql: ${TABLE}."REVENUE_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: previous_revenue {
    type: sum
    sql: ${TABLE}."PREVIOUS_REVENUE" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: avg_revenue_usd {
    type: average
    sql: ${TABLE}."REVENUE_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: avg_previous_revenue {
    type: average
    sql: ${TABLE}."PREVIOUS_REVENUE" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: m_profile_count {
    type: count_distinct
    sql: ${TABLE}."PROFILE_ID";;
  }

  measure: m_pct_of_profiles {
    type: percent_of_total
    sql: ${m_profile_count} ;;
  }

  measure: total_fx_invoices {
    type: sum
    sql: ${TABLE}."TOTAL_FX_INVOICES" ;;
  }

  measure: amount_per_fx_invoice{
    type: sum
    sql: ${TABLE}."AMOUNT_USD_FX_PER_INVOICE" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: avg_amount_per_fx_invoice{
    type: average
    sql: ${TABLE}."AMOUNT_USD_FX_PER_INVOICE" ;;
  }

  measure: fx_rate{
    type: average
    sql: ${TABLE}."FX_RATE" ;;
  }

  measure: total_fx_transactions{
    type: sum
    sql: ${TABLE}."TOTAL_FX_TRANSACTIONS" ;;
  }

  measure: total_amount_fx{
    type: sum
    sql: ${TABLE}."SUM_AMOUNT_USD_FX" ;;
  }

  measure: exchange_fee{
    type: sum
    sql: ${TABLE}."EXCHANGE_FEE" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: m_revenue_impact {
    type: number
    sql: ${revenue_usd}-${previous_revenue} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

}
