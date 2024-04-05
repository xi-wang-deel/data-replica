view: fact_eor_benefit_revenues_extend {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revenue.fact_eor_benefit_revenues
    -- if prod -- analytics.dbt_revenue.fact_eor_benefit_revenues
    ;;

  dimension: report_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."REPORT_ID" ;;
  }

  dimension: transaction_id {
    type: number
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension_group: invoice_created {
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
    sql: ${TABLE}."INVOICE_CREATED_AT" ;;
  }

  dimension_group: invoice_issued {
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
    sql: ${TABLE}."INVOICE_ISSUED_AT" ;;
  }

  dimension_group: invoice_paid {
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
    sql: ${TABLE}."INVOICE_PAID_AT" ;;
  }

  dimension: client_name {
    type: string
    sql: ${TABLE}."CLIENT_NAME" ;;
  }

  dimension: client_email {
    type: string
    sql: ${TABLE}."CLIENT_EMAIL" ;;
  }

  dimension: client_country {
    type: string
    sql: ${TABLE}."CLIENT_COUNTRY" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: employee_legal_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_LEGAL_NAME" ;;
  }

  dimension: employee_email {
    type: string
    sql: ${TABLE}."EMPLOYEE_EMAIL" ;;
  }

  dimension: employment_type {
    type: string
    sql: ${TABLE}."EMPLOYMENT_TYPE" ;;
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }

  dimension: invoice_currency {
    type: string
    sql: ${TABLE}."INVOICE_CURRENCY" ;;
  }

  dimension: contract_currency {
    type: string
    sql: ${TABLE}."CONTRACT_CURRENCY" ;;
  }

  dimension: fx_rate {
    type: number
    sql: ${TABLE}."FX_RATE" ;;
  }

  dimension: health_provider_name {
    type: string
    sql: ${TABLE}."HEALTH_PROVIDER_NAME" ;;
  }

  measure: health_benefit_usd {
    type: sum
    sql: ${TABLE}."HEALTH_BENEFIT_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: health_allowance_usd {
    type: sum
    sql: ${TABLE}."HEALTH_ALLOWANCE_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: health_fee_usd {
    type: sum
    sql: ${TABLE}."HEALTH_FEE_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: pension_fee_usd {
    type: sum
    sql: ${TABLE}."PENSION_FEE_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: total_eor_grid_revenue {
    type: sum
    sql: ${TABLE}."TOTAL_EOR_GRID_REVENUE" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: insurance_premium_paid_usd {
    type: sum
    sql: ${TABLE}."INSURANCE_PREMIUM_PAID_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: life_insurance_fee_usd {
    type: sum
    sql: ${TABLE}."LIFE_INSURANCE_FEE_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  measure: count_eor_contracts {
    type:  count_distinct
    sql: ${contract_id} ;;
  }

  measure: avg_eor_grid_revenue {
    type:  number
    value_format_name:  usd_0
    sql: ${total_eor_grid_revenue} / ${count_eor_contracts} ;;
    group_label: "AVG metrics"
  }

  measure: avg_health_fee {
    type:  average
    value_format_name:  usd_0
    sql: ${TABLE}."HEALTH_FEE_USD" ;;
    group_label: "AVG metrics"
  }

  measure: avg_pension_fee {
    type:  average
    value_format_name:  usd_0
    sql: ${TABLE}."PENSION_FEE_USD" ;;
    group_label: "AVG metrics"
  }

}
