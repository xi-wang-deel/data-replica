view: dim_customer_lifetime_value {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revenue.dim_customer_lifetime_value
    -- if prod -- analytics.dbt_revenue.dim_customer_lifetime_value
    ;;

  dimension: avg_months_tenure {
    group_label: "Population metrics"
    type: number
    sql: ${TABLE}."AVG_MONTHS" ;;
  }

  dimension: avg_usd_12 {
    group_label: "$ return in x months"
    type: number
    value_format: "$###,###.00"
    sql: ${TABLE}."AVG_USD_12" ;;
  }

  dimension: avg_usd_24 {
    group_label: "$ return in x months"
    type: number
    value_format: "$###,###.00"
    sql: ${TABLE}."AVG_USD_24" ;;
  }

  dimension: avg_usd_36 {
    group_label: "$ return in x months"
    type: number
    value_format: "$###,###.00"
    sql: ${TABLE}."AVG_USD_36" ;;
  }

  dimension: churned {
    group_label: "Population metrics"
    type: number
    sql: ${TABLE}."CHURN" ;;
  }

  dimension: company_size_segment {
    type: string
    primary_key: yes
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: median_months_tenure {
    group_label: "Population metrics"
    type: number
    sql: ${TABLE}."MEDIAN_MONTHS" ;;
  }

  dimension: median_usd_12 {
    group_label: "$ return in x months"
    type: number
    value_format: "$###,###.00"
    sql: ${TABLE}."MEDIAN_USD_12" ;;
  }

  dimension: median_usd_24 {
    group_label: "$ return in x months"
    type: number
    value_format: "$###,###.00"
    sql: ${TABLE}."MEDIAN_USD_24" ;;
  }

  dimension: median_usd_36 {
    group_label: "$ return in x months"
    type: number
    value_format: "$###,###.00"
    sql: ${TABLE}."MEDIAN_USD_36" ;;
  }

  dimension: not_churn_pct_12 {
    group_label: "Churn funnel % in x months"
    type: number
    value_format: "0.00"
    sql: ${TABLE}."NOT_CHURN_PCT_12" ;;
  }

  dimension: not_churn_pct_24 {
    group_label: "Churn funnel % in x months"
    type: number
    value_format: "0.00"
    sql: ${TABLE}."NOT_CHURN_PCT_24" ;;
  }

  dimension: not_churn_pct_36 {
    group_label: "Churn funnel % in x months"
    type: number
    value_format: "0.00"
    sql: ${TABLE}."NOT_CHURN_PCT_36" ;;
  }

  dimension: population {
    group_label: "Population metrics"
    type: number
    sql: ${TABLE}."POPULATION" ;;
  }

  dimension: total_after_24 {
    group_label: "$ return in x months"
    type: number
    sql: ${TABLE}."TOTAL_AFTER_24" ;;
  }

  dimension: total_after_36 {
    group_label: "$ return in x months"
    type: number
    sql: ${TABLE}."TOTAL_AFTER_36" ;;
  }

  ############
  #–--SETS---#
  ############

  set: detail {
    fields: [
      company_size_segment
    ]
  }

  ###############
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

}
