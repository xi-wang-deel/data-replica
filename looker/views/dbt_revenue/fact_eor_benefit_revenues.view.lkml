view: fact_eor_benefit_revenues {
  sql_table_name: "DBT_REVENUE"."FACT_EOR_BENEFIT_REVENUES"
    ;;

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: date_month {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."DATE_MONTH" AS TIMESTAMP_NTZ) ;;
  }

  dimension: health_fee_usd {
    type: number
    sql: ${TABLE}."HEALTH_FEE_USD" ;;
  }

  dimension: pension_fee_usd {
    type: number
    sql: ${TABLE}."PENSION_FEE_USD" ;;
  }

  dimension: revenue_premium_share_usd {
    type: number
    sql: ${TABLE}."REVENUE_PREMIUM_SHARE_USD" ;;
  }

  dimension: total_benefits_revenue_usd {
    type: number
    sql: ${TABLE}."TOTAL_BENEFITS_REVENUE_USD" ;;
  }

  measure: sum_health_fee_usd {
    type: sum
    sql: ${health_fee_usd} ;;
    value_format_name:: currency_value_format
  }

  measure: sum_pension_fee_usd {
    type: sum
    sql: ${pension_fee_usd} ;;
    value_format_name:: currency_value_format
  }

  measure: sum_revenue_premium_share_usd {
    type: sum
    sql: ${revenue_premium_share_usd} ;;
    value_format_name:: currency_value_format
  }

  measure: sum_total_benefits_revenue_usd {
    type: sum
    sql: ${total_benefits_revenue_usd} ;;
    value_format_name:: currency_value_format
  }

  measure: avg_total_benefits_revenue_usd {
    type: average
    sql: case when ${total_benefits_revenue_usd} > 0 then ${total_benefits_revenue_usd} end ;;
    value_format_name:: currency_value_format
  }
}
