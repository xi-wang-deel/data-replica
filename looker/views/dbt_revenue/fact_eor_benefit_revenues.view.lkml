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
    value_format_name: currency_value_format
  }

  dimension: pension_fee_usd {
    type: number
    sql: ${TABLE}."PENSION_FEE_USD" ;;
    value_format_name: currency_value_format
  }

  dimension: revenue_premium_share_usd {
    type: number
    sql: ${TABLE}."REVENUE_PREMIUM_SHARE_USD" ;;
    value_format_name: currency_value_format
  }

  dimension: premium_usd {
    type: number
    sql: ${TABLE}."PREMIUM_USD" ;;
    value_format_name: currency_value_format
  }

  dimension: health_contract {
    type: string
    sql: case when ${health_fee_usd} != 0 then ${contract_id} else null end ;;
    hidden: yes
  }

  dimension: pension_contract {
    type: string
    sql: case when ${pension_fee_usd} != 0 then ${contract_id} else null end ;;
    hidden: yes
  }

  dimension: premium_share_contract {
    type: string
    sql: case when ${revenue_premium_share_usd} != 0 then ${contract_id} else null end ;;
    hidden: yes
  }

  dimension: total_benefits_revenue_usd {
    type: number
    sql: coalesce(${pension_fee_usd}, 0) + coalesce(${health_fee_usd}, 0) + coalesce(${revenue_premium_share_usd}, 0) ;;
    value_format_name: currency_value_format
  }

  measure: count_health_contracts {
    type: count_distinct
    sql: ${health_contract} ;;
    drill_fields: [detail*]
  }

  measure: count_pension_contracts {
    type: count_distinct
    sql: ${pension_contract} ;;
    drill_fields: [detail*]
  }

  measure: count_premium_share_contracts {
    type: count_distinct
    sql: ${premium_share_contract} ;;
    drill_fields: [detail*]
  }

  measure: sum_health_fee_usd {
    type: sum
    sql: ${health_fee_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  measure: sum_pension_fee_usd {
    type: sum
    sql: ${pension_fee_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  measure: sum_revenue_premium_share_usd {
    type: sum
    sql: ${revenue_premium_share_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  measure: sum_total_benefits_revenue_usd {
    type: sum
    sql: ${total_benefits_revenue_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  measure: avg_total_benefits_revenue_usd {
    type: average
    sql: case when ${total_benefits_revenue_usd} > 0 then ${total_benefits_revenue_usd} end ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }



  set: detail {
    fields: [
      eor_contracts.eor_contract_id,
      contract.contract_oid,
      contract.admin_dash_link,
      contract.status,
      eor_contracts.employment_country,
      organization.company_name,
      eor_contracts.actual_start_date,
      date_month_month,
      health_fee_usd,
      pension_fee_usd,
      revenue_premium_share_usd,
      premium_usd,
      sum_total_benefits_revenue_usd
    ]
  }
}
